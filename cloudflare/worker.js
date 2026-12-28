const PROJECT = "elawseducation";
const ISSUER = "https://securetoken.google.com/" + PROJECT;
const JWKS_URL = "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";
const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
  "Access-Control-Allow-Headers": "Authorization,Content-Type",
  "Cache-Control": "no-store"
};

function reply(data, status=200) {
  return new Response(JSON.stringify(data), {status, headers:{...cors,"Content-Type":"application/json; charset=utf-8"}});
}
function b64url(s) {
  const t=s.replace(/-/g,"+").replace(/_/g,"/");
  return atob(t + "=".repeat((4-t.length%4)%4));
}
async function verifyToken(request, env) {
  const h=request.headers.get("Authorization")||"";
  if(!h.startsWith("Bearer ")) throw new Error("Connexion requise.");
  const token=h.slice(7), parts=token.split(".");
  if(parts.length!==3) throw new Error("Jeton invalide.");
  const header=JSON.parse(b64url(parts[0]));
  const payload=JSON.parse(b64url(parts[1]));
  if(header.alg!=="RS256" || !header.kid) throw new Error("Signature invalide.");
  const now=Math.floor(Date.now()/1000);
  if(payload.aud!==PROJECT || payload.iss!==ISSUER || !payload.sub ||
     payload.sub.length>128 || !payload.exp || payload.exp<=now ||
     !payload.iat || payload.iat>now+60) throw new Error("Jeton expiré ou non valide.");
  const keySet=await fetch(JWKS_URL,{cf:{cacheTtl:3600,cacheEverything:true}});
  if(!keySet.ok) throw new Error("Vérification de sécurité indisponible.");
  const keys=await keySet.json();
  const jwk=keys.keys.find(k=>k.kid===header.kid);
  if(!jwk) throw new Error("Clé de signature inconnue.");
  const key=await crypto.subtle.importKey("jwk",jwk,{name:"RSASSA-PKCS1-v1_5",hash:"SHA-256"},false,["verify"]);
  const signed=new TextEncoder().encode(parts[0]+"."+parts[1]);
  const signature=Uint8Array.from(b64url(parts[2]),c=>c.charCodeAt(0));
  if(!await crypto.subtle.verify("RSASSA-PKCS1-v1_5",key,signature,signed)) throw new Error("Signature du jeton incorrecte.");
  return payload;
}
function dayKey(){return new Date().toISOString().slice(0,10);}
function database(env){
  // Le tableau de bord Cloudflare a été configuré avec le binding BD.
  // DB reste accepté pour les déploiements qui utilisent l'ancien nom.
  const d1 = env.BD || env.DB;
  if(!d1) throw new Error("Base D1 introuvable : configurer le binding BD (ou DB).");
  return d1;
}
async function requireUser(request,env){
  const claims=await verifyToken(request,env);
  if(!claims.sub) throw new Error("Compte invalide.");
  return claims;
}
async function requireAdmin(request,env){
  const claims=await requireUser(request,env);
  if(!env.ADMIN_UID || claims.sub!==env.ADMIN_UID) throw new Error("Accès administrateur refusé.");
  return claims;
}
export default {
 async fetch(request,env){
  if(request.method==="OPTIONS") return new Response(null,{status:204,headers:cors});
  const url=new URL(request.url);
  try{
   if(url.pathname==="/api/health" && request.method==="GET") return reply({ok:true,service:"ProfTogo API"});
   if(url.pathname==="/api/heartbeat" && request.method==="POST"){
    const claims=await requireUser(request,env);
    const body=await request.json();
    const sid=String(body.sessionId||"");
    if(!/^[A-Za-z0-9_-]{16,80}$/.test(sid)) return reply({error:"Session invalide."},400);
    const uid=claims.sub, day=dayKey(), now=Date.now();
    const d1=database(env);
    const prior=await d1.prepare("SELECT uid,last_ms FROM sessions WHERE id=?").bind(sid).first();
    if(!prior){
      await d1.batch([
       d1.prepare("INSERT OR IGNORE INTO sessions(id,uid,day_key,started_ms,last_ms,seconds) VALUES(?,?,?,?,?,0)").bind(sid,uid,day,now,now),
       d1.prepare("INSERT OR IGNORE INTO daily_users(day_key,uid) VALUES(?,?)").bind(day,uid),
       d1.prepare("INSERT INTO usage_daily(day_key,logins,sessions,unique_users,total_seconds) VALUES(?,1,1,changes(),0) ON CONFLICT(day_key) DO UPDATE SET logins=logins+1,sessions=sessions+1,unique_users=unique_users+excluded.unique_users").bind(day)
      ]);
      return reply({ok:true,newSession:true});
    }
    if(prior.uid!==uid) return reply({error:"Session non autorisée."},403);
    const elapsed=Math.floor((now-prior.last_ms)/1000);
    const added=elapsed>0 && elapsed<=120 ? Math.min(elapsed,90):0;
    await d1.batch([
      d1.prepare("UPDATE sessions SET last_ms=?,seconds=seconds+? WHERE id=?").bind(now,added,sid),
      d1.prepare("INSERT INTO usage_daily(day_key,total_seconds) VALUES(?,?) ON CONFLICT(day_key) DO UPDATE SET total_seconds=total_seconds+excluded.total_seconds").bind(day,added)
    ]);
    return reply({ok:true,addedSeconds:added});
   }

   if(url.pathname==="/api/courses/contribute" && request.method==="POST"){
    const claims=await requireUser(request,env);
    if(!env.LEARNING_HASH_SECRET || String(env.LEARNING_HASH_SECRET).length<32)
      return reply({error:"La bibliothèque commune n'est pas encore configurée."},503);
    const length=Number(request.headers.get("Content-Length")||0);
    if(length>40000) return reply({error:"La proposition est trop volumineuse."},413);
    const body=await request.json();
    if(body.consent!==true) return reply({error:"Ton accord est nécessaire."},403);
    const clean=value=>typeof value==="string"?value.trim():"";
    const level=clean(body.level), subject=clean(body.subject), chapter=clean(body.chapter);
    const title=clean(body.title), content=clean(body.content);
    if(!level||!subject||!chapter||!title||content.length<40||content.length>30000||
       level.length>80||subject.length>80||chapter.length>120||title.length>180)
      return reply({error:"Informations du cours invalides ou incomplètes."},400);
    const encoder=new TextEncoder();
    const secret=await crypto.subtle.importKey("raw",encoder.encode(String(env.LEARNING_HASH_SECRET)),{name:"HMAC",hash:"SHA-256"},false,["sign"]);
    const digest=await crypto.subtle.sign("HMAC",secret,encoder.encode("course:"+claims.sub));
    const contributorHash=Array.from(new Uint8Array(digest)).map(b=>b.toString(16).padStart(2,"0")).join("");
    const d1=database(env);
    const recent=await d1.prepare("SELECT COUNT(*) AS n FROM shared_course_candidates WHERE contributor_hash=? AND created_ms>?").bind(contributorHash,Date.now()-86400000).first();
    if(Number(recent?.n||0)>=5) return reply({error:"Limite de 5 propositions par jour atteinte."},429);
    const id=crypto.randomUUID();
    await d1.prepare("INSERT INTO shared_course_candidates(id,contributor_hash,level,subject,chapter,title,content,status,created_ms) VALUES(?,?,?,?,?,?,?,'pending',?)").bind(id,contributorHash,level,subject,chapter,title,content,Date.now()).run();
    return reply({ok:true,status:"pending_review",message:"Proposition reçue. Elle sera vérifiée avant toute diffusion."},202);
   }
   if(url.pathname==="/api/admin/courses/pending" && request.method==="GET"){
    await requireAdmin(request,env);
    const rows=await database(env).prepare("SELECT id,level,subject,chapter,title,content,created_ms FROM shared_course_candidates WHERE status='pending' ORDER BY created_ms ASC LIMIT 30").all();
    return reply({courses:rows.results||[]});
   }
   if(url.pathname==="/api/admin/courses/review" && request.method==="POST"){
    await requireAdmin(request,env);
    const body=await request.json(), id=String(body.id||""), decision=String(body.decision||"");
    if(!/^[0-9a-f-]{36}$/i.test(id)||!["approved","rejected"].includes(decision)) return reply({error:"Décision invalide."},400);
    const d1=database(env), candidate=await d1.prepare("SELECT * FROM shared_course_candidates WHERE id=? AND status='pending'").bind(id).first();
    if(!candidate) return reply({error:"Proposition introuvable ou déjà traitée."},404);
    if(decision==="approved"){
      await d1.batch([
       d1.prepare("INSERT INTO shared_course_library(id,level,subject,chapter,title,content,source_count,validated_ms) VALUES(?,?,?,?,?,?,1,?)").bind(candidate.id,candidate.level,candidate.subject,candidate.chapter,candidate.title,candidate.content,Date.now()),
       d1.prepare("UPDATE shared_course_candidates SET status='approved',reviewed_ms=? WHERE id=?").bind(Date.now(),id)
      ]);
    }else await d1.prepare("UPDATE shared_course_candidates SET status='rejected',reviewed_ms=? WHERE id=?").bind(Date.now(),id).run();
    return reply({ok:true,status:decision});
   }
   if(url.pathname==="/api/courses/library" && request.method==="GET"){
    await requireUser(request,env);
    const level=url.searchParams.get("level")||"", subject=url.searchParams.get("subject")||"";
    if(!level||level.length>80||subject.length>80) return reply({error:"Classe ou matière invalide."},400);
    const rows=await database(env).prepare("SELECT id,level,subject,chapter,title,content,validated_ms FROM shared_course_library WHERE level=? AND subject=? ORDER BY validated_ms DESC LIMIT 50").bind(level,subject).all();
    return reply({courses:rows.results||[]});
   }
   if(url.pathname==="/api/learning/aggregate" && request.method==="POST"){
    const claims=await requireUser(request,env);
    if(!env.LEARNING_HASH_SECRET || String(env.LEARNING_HASH_SECRET).length<32)
      return reply({error:"Le service pédagogique collectif n'est pas encore configuré."},503);
    const length=Number(request.headers.get("Content-Length")||0);
    if(length>2048) return reply({error:"Événement trop volumineux."},413);
    const body=await request.json();
    if(body.consent!==true) return reply({error:"Consentement requis."},403);
    const validId=value=>typeof value==="string" && /^[A-Za-z0-9._:-]{1,100}$/.test(value);
    const {levelId,subjectId,chapterId,skillId}=body;
    if(!validId(levelId)||!validId(subjectId)||!validId(chapterId)||!validId(skillId)||typeof body.correct!=="boolean")
      return reply({error:"Indicateurs pédagogiques invalides."},400);
    const day=dayKey();
    const encoder=new TextEncoder();
    const secret=await crypto.subtle.importKey("raw",encoder.encode(String(env.LEARNING_HASH_SECRET)),{name:"HMAC",hash:"SHA-256"},false,["sign"]);
    // Hachage pseudonyme limité à une journée : aucun UID n'est enregistré dans les tables pédagogiques.
    const digest=await crypto.subtle.sign("HMAC",secret,encoder.encode(day+":"+claims.sub));
    const contributorHash=Array.from(new Uint8Array(digest)).map(b=>b.toString(16).padStart(2,"0")).join("");
    const d1=database(env);
    const rate=await d1.prepare("INSERT INTO learning_rate_daily(day_key,contributor_hash,event_count) VALUES(?,?,1) ON CONFLICT(day_key,contributor_hash) DO UPDATE SET event_count=event_count+1 WHERE event_count<100").bind(day,contributorHash).run();
    if(!rate.meta || rate.meta.changes===0) return reply({error:"Limite quotidienne d'envoi atteinte."},429);
    const cohort=await d1.prepare("INSERT OR IGNORE INTO learning_skill_contributors_daily(day_key,level_id,subject_id,chapter_id,skill_id,contributor_hash) VALUES(?,?,?,?,?,?)")
      .bind(day,levelId,subjectId,chapterId,skillId,contributorHash).run();
    const isNew=!!(cohort.meta && cohort.meta.changes>0);
    await d1.prepare("INSERT INTO learning_skill_daily(day_key,level_id,subject_id,chapter_id,skill_id,attempts,correct,wrong,contributor_count) VALUES(?,?,?,?,?,1,?,?,?) ON CONFLICT(day_key,level_id,subject_id,chapter_id,skill_id) DO UPDATE SET attempts=attempts+1,correct=correct+excluded.correct,wrong=wrong+excluded.wrong,contributor_count=contributor_count+excluded.contributor_count")
      .bind(day,levelId,subjectId,chapterId,skillId,body.correct?1:0,body.correct?0:1,isNew?1:0).run();
    return reply({ok:true,accepted:true});
   }
   if(url.pathname==="/api/learning/insights" && request.method==="GET"){
    await requireUser(request,env);
    const levelId=url.searchParams.get("levelId")||"";
    const subjectId=url.searchParams.get("subjectId")||"";
    const validId=value=>/^[A-Za-z0-9._:-]{1,100}$/.test(value);
    if(!validId(levelId)) return reply({error:"Niveau invalide."},400);
    if(subjectId && !validId(subjectId)) return reply({error:"Matière invalide."},400);
    const d1=database(env);
    const query=subjectId
      ? "SELECT level_id,subject_id,chapter_id,skill_id,SUM(attempts) attempts,SUM(correct) correct,SUM(wrong) wrong,MAX(contributor_count) cohort FROM learning_skill_daily WHERE day_key>=date('now','-6 days') AND level_id=? AND subject_id=? GROUP BY level_id,subject_id,chapter_id,skill_id HAVING MAX(contributor_count)>=10 ORDER BY SUM(wrong)*1.0/CASE WHEN SUM(attempts)=0 THEN 1 ELSE SUM(attempts) END DESC LIMIT 30"
      : "SELECT level_id,subject_id,chapter_id,skill_id,SUM(attempts) attempts,SUM(correct) correct,SUM(wrong) wrong,MAX(contributor_count) cohort FROM learning_skill_daily WHERE day_key>=date('now','-6 days') AND level_id=? GROUP BY level_id,subject_id,chapter_id,skill_id HAVING MAX(contributor_count)>=10 ORDER BY SUM(wrong)*1.0/CASE WHEN SUM(attempts)=0 THEN 1 ELSE SUM(attempts) END DESC LIMIT 30";
    const rows=subjectId
      ? await d1.prepare(query).bind(levelId,subjectId).all()
      : await d1.prepare(query).bind(levelId).all();
    return reply({minimumCohort:10,windowDays:7,insights:(rows.results||[]).map(r=>({levelId:r.level_id,subjectId:r.subject_id,chapterId:r.chapter_id,skillId:r.skill_id,attempts:r.attempts,correct:r.correct,wrong:r.wrong,contributorCount:r.cohort}))});
   }
   if(url.pathname==="/api/admin/usage" && request.method==="GET"){
    await requireAdmin(request,env);
    const d1=database(env);
    const rows=await d1.prepare("SELECT d.day_key, d.logins,d.sessions,d.unique_users,d.total_seconds FROM usage_daily d ORDER BY day_key DESC LIMIT 7").all();
    const today=dayKey();
    const t=rows.results.find(r=>r.day_key===today)||{day_key:today,logins:0,sessions:0,unique_users:0,total_seconds:0};
    return reply({today:{date:today,loginCount:t.logins, sessions:t.sessions,uniqueUsers:t.unique_users,totalSeconds:t.total_seconds},days:rows.results.map(r=>({date:r.day_key,loginCount:r.logins,sessions:r.sessions,uniqueUsers:r.unique_users,totalSeconds:r.total_seconds}))});
   }
   return reply({error:"Route introuvable."},404);
  }catch(e){return reply({error:e.message||"Erreur serveur."},401);}
 }
};
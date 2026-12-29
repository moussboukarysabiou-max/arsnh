import webpush from "npm:web-push@3.6.7";
Deno.serve(async (req) => {
 if(req.method==="OPTIONS") return new Response("ok");
 if(req.method!=="POST") return new Response("Method not allowed",{status:405});
 const secret=Deno.env.get("ARSNH_WEBHOOK_SECRET");
 if(!secret || req.headers.get("x-arsnh-webhook-secret")!==secret) return new Response("Unauthorized",{status:401});
 const url=Deno.env.get("SUPABASE_URL"), key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
 const pub=Deno.env.get("VAPID_PUBLIC_KEY"), priv=Deno.env.get("VAPID_PRIVATE_KEY");
 if(!url||!key||!pub||!priv) return new Response("Missing server configuration",{status:500});
 webpush.setVapidDetails(Deno.env.get("VAPID_SUBJECT")||"mailto:contact@arsnh.org",pub,priv);
 const payload=await req.json(), n=payload.record??payload;
 if(!n?.recipient_id||!n?.title||!n?.body) return new Response("Invalid notification payload",{status:400});
 const headers={apikey:key,Authorization:"Bearer "+key,"Content-Type":"application/json"};
 const q=new URLSearchParams({user_id:"eq."+n.recipient_id,select:"id,subscription"});
 const res=await fetch(url+"/rest/v1/arsnh_push_subscriptions?"+q,{headers});
 if(!res.ok) return new Response(await res.text(),{status:502});
 const subs=await res.json();
 const message=JSON.stringify({title:n.title,body:n.body,url:n.target_url||"/arsnh/espace-pedagogique.html",notificationId:n.id});
 const results=await Promise.allSettled(subs.map(async (s:any)=>{
  try{await webpush.sendNotification(s.subscription,message);}
  catch(e:any){
   if(e?.statusCode===404||e?.statusCode===410) await fetch(url+"/rest/v1/arsnh_push_subscriptions?id=eq."+s.id,{method:"DELETE",headers:{...headers,Prefer:"return=minimal"}});
   throw e;
  }
 }));
 return new Response(JSON.stringify({subscriptions:subs.length,delivered:results.filter(x=>x.status==="fulfilled").length,failed:results.filter(x=>x.status==="rejected").length}),{headers:{"Content-Type":"application/json"}});
});

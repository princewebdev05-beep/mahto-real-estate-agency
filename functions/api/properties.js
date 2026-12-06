import { neon } from "@neondatabase/serverless";
const txt=(v,n=120)=>typeof v==="string"?v.trim().slice(0,n):"";
const num=v=>v===null||v===undefined||v===""?null:Number.isFinite(Number(v))&&Number(v)>=0?Number(v):NaN;
const escapeLike=s=>s.replace(/[\\%_]/g,"\\$&");
export async function onRequestGet({request,env}){
  const out=(d,s=200)=>Response.json(d,{status:s,headers:{"Cache-Control":s===200?"public, max-age=60, stale-while-revalidate=300":"no-store","X-Content-Type-Options":"nosniff"}});
  if(!env.DATABASE_URL)return out({properties:[],total:0,error:"Listing service is not configured."},503);
  const q=new URL(request.url).searchParams,min=num(q.get("budgetMin")),max=num(q.get("budgetMax")),amin=num(q.get("areaMin")),amax=num(q.get("areaMax"));
  if([min,max,amin,amax].some(Number.isNaN))return out({error:"Budget and area filters must be non-negative numbers."},400);
  if((min!==null&&max!==null&&max<min)||(amin!==null&&amax!==null&&amax<amin))return out({error:"Maximum values must be at least minimum values."},400);
  const rawLimit=q.get("limit"),rawOffset=q.get("offset");
  const limit=rawLimit===null||rawLimit===""?60:Math.min(100,Math.max(1,Math.trunc(Number(rawLimit))));
  const offset=rawOffset===null||rawOffset===""?0:Math.max(0,Math.trunc(Number(rawOffset)));
  if(!Number.isFinite(limit)||!Number.isFinite(offset))return out({error:"Invalid pagination parameters."},400);
  const vals=[],where=["is_active=TRUE","admin_approved=TRUE","archived_at IS NULL"];
  const add=(c,v,o="=")=>{vals.push(v);where.push(c+" "+o+" $"+vals.length)};
  const addCi=(c,v)=>{vals.push(v);where.push(`LOWER(${c}) = LOWER($${vals.length})`)};
  const search=txt(q.get("search"));
  if(search){vals.push("%"+escapeLike(search)+"%");const n="$"+vals.length;where.push(`(title ILIKE ${n} ESCAPE '\\' OR locality ILIKE ${n} ESCAPE '\\' OR district ILIKE ${n} ESCAPE '\\' OR city ILIKE ${n} ESCAPE '\\' OR pin_code ILIKE ${n} ESCAPE '\\' OR state ILIKE ${n} ESCAPE '\\')`)}
  for(const [k,c] of [["district","district"],["city","city"],["locality","locality"],["pinCode","pin_code"]]){const v=txt(q.get(k));if(v)addCi(c,v)}
  for(const [k,c] of [["propertyType","property_type"],["availability","availability_status"]]){const v=txt(q.get(k));if(v)add(c,v)}
  if(min!==null)add("asking_price",min,">=");if(max!==null)add("asking_price",max,"<=");
  const unit=txt(q.get("areaUnit"),20);
  if(amin!==null||amax!==null){if(unit)add("area_unit",unit);if(amin!==null)add("area_value",amin,">=");if(amax!==null)add("area_value",amax,"<=")}
  const sorts={newest:"created_at DESC",price_asc:"asking_price ASC NULLS LAST, created_at DESC",price_desc:"asking_price DESC NULLS LAST, created_at DESC",updated:"updated_at DESC"};
  const sort=sorts[txt(q.get("sort"),20)]||"featured DESC, created_at DESC";
  vals.push(limit,offset);
  const limParam="$"+(vals.length-1),offParam="$"+vals.length;
  try{
    const sql=neon(env.DATABASE_URL);
    const rows=await sql.query(`SELECT id,slug,title,property_type,locality,district,city,state,pin_code,general_location,asking_price,additional_charges,area_value,area_unit,summary,description,photo_url,photo_alt,photos,availability_status,verification_status,updated_at,COUNT(*) OVER()::int AS _total FROM properties WHERE ${where.join(" AND ")} ORDER BY ${sort} LIMIT ${limParam} OFFSET ${offParam}`,vals);
    const total=rows.length?rows[0]._total:0;
    const properties=rows.map(({_total,...rest})=>rest);
    return out({properties,total,limit,offset});
  }catch(e){console.error("Property query failed",e instanceof Error?e.message:"unknown");return out({error:"Unable to load listings.",properties:[],total:0},500)}
}
export async function onRequest({request,...rest}){if(request.method!=="GET")return Response.json({error:"Method not allowed."},{status:405,headers:{Allow:"GET"}});return onRequestGet({request,...rest})}

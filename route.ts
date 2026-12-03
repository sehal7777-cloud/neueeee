import { NextRequest, NextResponse } from "next/server";
import { createClient } from "@supabase/supabase-js";

export async function GET(request: NextRequest) {
  const scopeType = request.nextUrl.searchParams.get("scopeType");
  const scopeId = request.nextUrl.searchParams.get("scopeId");
  const limitRaw = Number(request.nextUrl.searchParams.get("limit") ?? "20");

  if (!["building", "neighborhood"].includes(scopeType ?? "") ||
      !scopeId || !/^[0-9a-f-]{36}$/i.test(scopeId)) {
    return NextResponse.json({error:{code:"BAD_REQUEST",message:"scopeType und gültige scopeId sind erforderlich."}}, {status:400});
  }

  const token = request.headers.get("authorization")?.replace(/^Bearer\s+/i, "");
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const anonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!token) return NextResponse.json({error:{code:"UNAUTHORIZED",message:"Bearer Token fehlt."}}, {status:401});
  if (!url || !anonKey) return NextResponse.json({error:{code:"CONFIG_ERROR",message:"Supabase-Konfiguration fehlt."}}, {status:500});

  const limit = Number.isFinite(limitRaw) ? Math.min(Math.max(limitRaw,1),50) : 20;
  const supabase = createClient(url, anonKey, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { persistSession: false, autoRefreshToken: false }
  });

  const { data: { user }, error: authError } = await supabase.auth.getUser(token);
  if (authError || !user) return NextResponse.json({error:{code:"UNAUTHORIZED",message:"Ungültige Anmeldung."}}, {status:401});

  let query = supabase.from("posts").select("id,author_id,scope,building_id,neighborhood_id,body,created_at")
    .order("created_at",{ascending:false}).limit(limit);
  query = scopeType === "building"
    ? query.eq("scope","building").eq("building_id",scopeId)
    : query.eq("scope","neighborhood").eq("neighborhood_id",scopeId);

  const {data,error} = await query;
  if (error) return NextResponse.json({error:{code:"QUERY_FAILED",message:"Feed konnte nicht geladen werden."}}, {status:500});
  return NextResponse.json({data});
}

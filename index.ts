export type ScopeType = "building" | "neighborhood";
export type MembershipStatus = "pending" | "active" | "ended" | "rejected";

export interface FeedPost {
  id: string;
  author_id: string;
  scope: ScopeType;
  building_id: string | null;
  neighborhood_id: string | null;
  body: string;
  created_at: string;
}

export interface ApiError {
  error: { code: string; message: string };
}

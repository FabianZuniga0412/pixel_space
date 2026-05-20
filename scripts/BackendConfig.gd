extends Node

# Public client configuration for the Supabase-backed web build.
# Fill these values after creating the Supabase project.
const SUPABASE_URL := ""
const SUPABASE_ANON_KEY := ""
const SUBMIT_SCORE_FUNCTION := "submit-score"
const LEADERBOARD_VIEW := "leaderboard_top_20"

func is_configured() -> bool:
	return not SUPABASE_URL.is_empty() and not SUPABASE_ANON_KEY.is_empty()

func get_submit_score_url() -> String:
	return "%s/functions/v1/%s" % [SUPABASE_URL.rstrip("/"), SUBMIT_SCORE_FUNCTION]

func get_leaderboard_url() -> String:
	return "%s/rest/v1/%s?select=nickname,score" % [SUPABASE_URL.rstrip("/"), LEADERBOARD_VIEW]

func get_json_headers() -> Array[String]:
	return [
		"Content-Type: application/json",
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + SUPABASE_ANON_KEY
	]

func get_rest_headers() -> Array[String]:
	return [
		"apikey: " + SUPABASE_ANON_KEY,
		"Authorization: Bearer " + SUPABASE_ANON_KEY
	]

func get_missing_configuration_message() -> String:
	return "Supabase is not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY in BackendConfig.gd"

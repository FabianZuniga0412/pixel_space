extends Node

# Public client configuration for the Supabase-backed web build.
# Fill these values after creating the Supabase project.
const SUPABASE_URL := "https://lnsajqipfahtqwivjqfe.supabase.co"
const SUPABASE_ANON_KEY := "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxuc2FqcWlwZmFodHF3aXZqcWZlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkzMTU1NTcsImV4cCI6MjA5NDg5MTU1N30.E9JY82Py0Q8KdWty6dlFGWh9qF56ohKkrJjSOeOqs2U"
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

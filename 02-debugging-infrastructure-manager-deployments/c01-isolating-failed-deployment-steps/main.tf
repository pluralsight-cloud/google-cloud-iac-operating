resource "google_firestore_database" "database" {
  name        = var.database_name
  location_id = "nam5"

  type = "FIRESTORE_NATIVE"
}

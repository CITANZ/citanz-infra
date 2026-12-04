module "foundation" {
  source        = "../../../modules/bootstrap-foundation"
  state_buckets = local.state_buckets
}

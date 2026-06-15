locals {
  common_name_suffix = "${var.project}-${var.env}"
  az_names = slice(data.aws_availability_zones.available.names, 0, 2)
}
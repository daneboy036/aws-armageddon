# I opted to not include the s3 gateway endpoint since I'll keep the nat gateway
# resource "aws_vpc_endpoint" "chewbacca_vpce_s3_gw01" {
#   vpc_id            = aws_vpc.chewbacca_vpc01.id
#   service_name      = "com.amazonaws.${data.aws_region.chewbacca_region01.name}.s3"
#   vpc_endpoint_type = "Gateway"

#   route_table_ids = [
#     aws_route_table.chewbacca_private_rt01.id
#   ]

#   tags = {
#     Name = "${local.chewbacca_prefix}-vpce-s3-gw01"
#   }
# }

resource "aws_security_group" "vpc_endpoint_sg" {
  name        = "${local.name_tag}VPC-Endpoint-SG"
  description = "Restrict access to vpc endpoints only to the web server security group"
  vpc_id      = module.vpc.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.name_tag}VPC-Endpoint-SG"
  }
}

resource "aws_vpc_endpoint" "private_links" {
  count = length(var.vpc_endpoint_services)

  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.${var.region}.${var.vpc_endpoint_services[count.index]}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [module.vpc.private_subnet_ids[0]]
  service_region      = var.region
  private_dns_enabled = true
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]

  tags = {
    Name = "${local.name_tag}-vpc-endpoint-${var.vpc_endpoint_services[count.index]}"
  }
}

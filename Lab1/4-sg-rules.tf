# web security group rules
resource "aws_vpc_security_group_egress_rule" "web_sg_allow_all_outbound" {
  security_group_id = aws_security_group.lab_1_web_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_sg_allow_http_inbound" {
  security_group_id = aws_security_group.lab_1_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_sg_allow_https_inbound" {
  security_group_id = aws_security_group.lab_1_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# rds security group rules
resource "aws_vpc_security_group_egress_rule" "rds_sg_allow_all_outbound" {
  security_group_id = aws_security_group.lab1_rds_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "rds_sg_allow_mysql_inbound" {
  security_group_id            = aws_security_group.lab1_rds_sg.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  referenced_security_group_id = aws_security_group.lab_1_web_sg.id
}

# vpc end point security group rules
resource "aws_vpc_security_group_egress_rule" "vpc_endpoint_sg_allow_all_outbound" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "vpc_endpoint_sg_allow_mysql_inbound" {
  security_group_id            = aws_security_group.vpc_endpoint_sg.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.lab_1_web_sg.id
}

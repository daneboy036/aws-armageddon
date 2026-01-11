# Required Resources
# aws_security_group -- security group rules for rds instance
# aws_db_subnet_group -- subnet group for rds instance --- these are the subnets you want your rds instance to be in
# aws_rds_instance

resource "aws_security_group" "lab1_rds_sg" {
  name        = "${local.name_tag}-rds-sg"
  description = "RDS Security Group"
  vpc_id      = module.vpc.vpc_id

  tags = {
    Name = "${local.name_tag}-rds-sg"
  }
}

resource "aws_db_subnet_group" "lab1_rds_subnet_group" {
  name       = "${local.name_tag}-rds-subnet-group"
  subnet_ids = module.vpc.private_subnet_ids
  tags = {
    Name = "${local.name_tag}-rds-subnet-group"
  }
}

resource "aws_db_instance" "lab1_rds_instance" {
  identifier             = "${local.name_tag}-rds-instance"
  db_subnet_group_name   = aws_db_subnet_group.lab1_rds_subnet_group.name
  vpc_security_group_ids = [aws_security_group.lab1_rds_sg.id]
  allocated_storage      = 20

  engine         = var.db_engine
  instance_class = var.db_instance_class
  db_name        = var.db_name
  username       = var.db_username
  password       = var.db_password

  publicly_accessible = false
  skip_final_snapshot = true

  # TODO: add multi_az, backups and monitoring

  tags = {
    Name = "${local.name_tag}-rds-instance"
  }
}

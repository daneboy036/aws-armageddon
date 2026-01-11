# params to store in ssm
resource "aws_ssm_parameter" "lab_1_db_endpoint_param" {
  name  = "/lab/db/endpoint"
  type  = "String"
  value = aws_db_instance.lab1_rds_instance.address

  tags = {
    Name = "${local.name_tag}-param-db-endpoint"
  }
}

resource "aws_ssm_parameter" "lab_1_db_port_param" {
  name  = "/lab/db/port"
  type  = "String"
  value = tostring(aws_db_instance.lab1_rds_instance.port)

  tags = {
    Name = "${local.name_tag}-param-db-port"
  }
}

resource "aws_ssm_parameter" "lab_1_db_name_param" {
  name  = "/lab/db/name"
  type  = "String"
  value = var.db_name

  tags = {
    Name = "${local.name_tag}-param-db-name"
  }
}

# secrets to store in secrets manager
resource "aws_secretsmanager_secret" "lab_1_db_secret" {
  name                    = local.db_secret_name
  recovery_window_in_days = 0 # number of days secrets manager waits before it can delete the secret. 0 means force deletion
}

# secret will contain json that holds connection info for rds
# secret version is used to manage the value of hte secret
resource "aws_secretsmanager_secret_version" "lab_1_db_secret_version" {
  secret_id = aws_secretsmanager_secret.lab_1_db_secret.id
  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
    engine   = var.db_engine
    host     = aws_db_instance.lab1_rds_instance.address
    port     = aws_db_instance.lab1_rds_instance.port
    dbname   = var.db_name
  })
}

# Todo add rotation rule

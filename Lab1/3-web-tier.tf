# Required Resources
# aws_instance -- web server instance
# aws_instance_profile -- instance profile for web server to access rds instance 
# aws_iam_role -- iam role for instance profile
# aws_iam_role_policy_attachment -- attach policy to iam role
# aws_iam_policy_document -- policy document for instance
data "aws_iam_policy_document" "lab_1_assume_role_policy" {
  statement {
    sid    = "EC2AssumeRole"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lab_1_ec2_role" {
  name               = "${local.name_tag}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.lab_1_assume_role_policy.json
}

# allow management of instance using ssm (no need for ssh!!)
resource "aws_iam_role_policy_attachment" "lab_1_ec2_ssm_attachment" {
  role       = aws_iam_role.lab_1_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# allow reading and writing from aws secrets manager
resource "aws_iam_role_policy_attachment" "lab_1_ec2_secrets_manager_attachment" {
  role       = aws_iam_role.lab_1_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}

# allow instance to run the cloudwatch agent to publish metrics, logs and metatdata to CloudWatch
resource "aws_iam_role_policy_attachment" "lab_1_ec2_cw_attachment" {
  role       = aws_iam_role.lab_1_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# with this I believe you'd remove the CloudWatchAgentServerPolicy attachment but you'd also need to add permission to write the custom metric
# resource "aws_iam_policy" "chewbacca_leastpriv_cwlogs01" {
#   name        = "${local.chewbacca_prefix}-lp-cwlogs01"
#   description = "Least-privilege CloudWatch Logs write for the app log group"

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Sid    = "WriteLogs"
#         Effect = "Allow"
#         Action = [
#           "logs:CreateLogStream",
#           "logs:PutLogEvents",
#           "logs:DescribeLogStreams"
#         ]
#         Resource = [
#           "${aws_cloudwatch_log_group.chewbacca_log_group01.arn}:*"
#         ]
#       }
#     ]
#   })
# }

resource "aws_iam_role_policy" "lab_1_ec2_secret_policy" {
  name = "${local.name_tag}-ec2-secret-policy"
  role = aws_iam_role.lab_1_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue", # get encrypted secret value
          "secretsmanager:DescribeSecret"  # get secret metadata lik arn, version ids, rotation schedule...
        ]
        Resource = "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${local.db_secret_name}"
      },
      {
        Effect : "Allow",
        Action : [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ],
        Resource : "arn:aws:ssm:${var.region}:${data.aws_caller_identity.current.account_id}:parameter/lab/db/*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "lab_1_ec2_instance_profile" {
  name = "${local.name_tag}-ec2-instance-profile"
  role = aws_iam_role.lab_1_ec2_role.name
}

resource "aws_security_group" "lab_1_web_sg" {
  name        = "${local.name_tag}-web-sg"
  description = "Web Server Security Group"
  vpc_id      = module.vpc.vpc_id

}

resource "aws_cloudwatch_log_group" "lab_1_ec2_log_group" {
  name              = "/aws/ec2/${local.name_tag}-ec2-log-group"
  retention_in_days = 7

  tags = {
    Name = "${local.name_tag}-ec2-log-group"
  }
}

resource "aws_instance" "lab_1_ec2_instance" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = module.vpc.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.lab_1_web_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.lab_1_ec2_instance_profile.name

  user_data = templatefile("./user_data.sh", {
    db_secret_name = local.db_secret_name,
    log_group      = aws_cloudwatch_log_group.lab_1_ec2_log_group.name
  })

  key_name = "BMC7-General"

  tags = {
    Name = "${local.name_tag}-web-sg"
  }
}

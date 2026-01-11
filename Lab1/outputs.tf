output "web_instance_public_ip" {
  value = aws_instance.lab_1_ec2_instance.public_ip
}

output "web_instance_public_domain" {
  value = "http://${aws_instance.lab_1_ec2_instance.public_dns}"
}

output "web_instance_public_url_with_ip" {
  value = "http://${aws_instance.lab_1_ec2_instance.public_ip}"
}

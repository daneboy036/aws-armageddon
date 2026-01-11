# Overview

# VPC Endpoint -- Interface

https://dev.to/sepiyush/creating-and-linking-vpc-endpoint-of-type-interface-using-terraform-and-aws-management-console-2oo

https://medium.com/@prakashkop054/s03-nw04-implementing-vpc-interface-endpoints-using-terraform-and-terragrunt-975a50526a5f

- interface endpoints can use security groups
  - since it's just an ein you can protect it with a security group
  - you can control what can access the endpoint
  - so you could make it to where only a certain security group can send traffic to it
  - if you use an sg you must allow inbound on 443
- you can provisionion them into public or private subnets but it's generally recommended to put them in private subnets
  - putting it in a public subnet would potentially result in it being publicly available from the internet
  - an ENI will be created in each subnet you create the interface endpoint in
- `private_dns_enabled` means that services in the vpc can automatically use the endpoint (they'll properly resolve something like com.amazonaws.us-east-2.s3 the the eni's private ip)

```
# list service names
aws ec2 describe-vpc-endpoint-services --region us-east-1 --query 'ServiceDetails[*].ServiceName'
```

`com.amazonaws.us-east-1.ssm`
`com.amazonaws.us-east-1.secretsmanager`
`com.amazonaws.us-east-1.kms`
`com.amazonaws.us-east-1.logs`

# CloudWatch and Boto

- doing it in python should be cheaper than turning on enhanced monitoring
- TODO --> see if anyone opted for enhanced monotoring and/or rds log exports

```python
import boto3
# client can push metrics, list them and create alarms if you want
cloudwatfch = boto3.client("cloudwatch", region_name="us-east-1")
cloudwatch.put_metric_data(
    Namespace="/Lab1/RDS", # container for metrics ex: /aws/ec2 or /aws/rds
    MetricData=[{
        "MetricName": "DBConnectionErrors", # name of the metric
        "Dimensions": [ # key/value pairs to differentiate metrics so this way we could keep the same metric for mutliple databases if we wanted in the same contianer. you could even add something like environment to filter on
            {
                "Name": "DBInstanceIdentifier",
                "Value": db_name
            }
        ],
        "Unit": "Count", # count, percent, bytes, seeconds
        "Value": 1 # number to record
    }]
)# each time this executes, we'll have an additional log entry that we can later sum, average...
```

# CloudWatch Metric Alarm

breaching: missing data is treated as breaching threshold
notBreaching: treated as within threshold
ignore: missing data is ignored
missing: ignored, if all of data missing in the period range, alarm INSUFFICIENT_DATA
if not specified, missing is used.

https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/AlarmThatSendsEmail.html#alarms-and-missing-data

# Troubleshooting -- Lab 1

`Host: armageddon-lab1-rds-instance.cc3gmim4e8mb.us-east-1.rds.amazonaws.com, user: admin, password: StrongPassword123!, port: 3306, db: armageddondb`

`journalctl -u rdsapp` -- view stderr and out from app
`sudo dnf install mariadb105` -- install mysql client

## Flask

```python
import sys

print("App running", file=sys.stderr)
print("App running", file=sys.stdout)

```

## Secret Manager

Secret Manager Error on TF Apply: `You can't create this secret because a secret with this name is already scheduled for deletion.`

- this happens because when you do a terraform destroy, the secret isn't deleted, it's scheduled for deletion (7-30 days). The name is reserved until the secret is deleted

`aws secretsmanager delete-secret --secret-id armageddon-lab1/rds/mysql --force-delete-without-recovery`
`aws secretsmanager restore-secret --secret-id armageddon-lab1/rds/mysql `

- alternatively add a random suffix to the end of the secret name
- In the `secretsmanager_secret` resource set `recovery_window_in_days` to 0
  - having it not 0 protects against accidental deletion and allows you to restore secrets if they're inappropriately deletee

## CloudWatch Agent

```bash
ps aux | grep amazon-cloudwatch-agent # check if the process is running
sudo journalctl -u amazon-cloudwatch-agent # check logs for agent
sudo vi /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json # view agent config

sudo systemctl status amazon-cloudwatch-agent
sudo systemctl restart amazon-cloudwatch-agent
```

- I had some issues in the config file.
- systemctl isn't a supported type so I had to use logging in python

# Resources

https://github.com/BalericaAI/armageddon
https://publish.obsidian.md/hub/06+-+Inbox/Obsidian2Mkdocs
https://medium.com/@AaronLJ/terraform-aws-setting-up-cloudwatch-agents-with-terraform-1c0052dd90ea
https://stackoverflow.com/questions/64216169/flask-stderr-print-to-file

# TODO

[x] Handle connection errors
[x] Notification and alarm for connection errors
[x] Test alarm
[x] Answer questions and take screenshots

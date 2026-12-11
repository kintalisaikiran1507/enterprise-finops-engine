terraform{
	required_providers{
		aws={
			source="hashicorp/aws"
			version="~>5.0"
		}
	}
}

provider "aws"{
	region=var.region
	skip_credentials_validation=True
	skip_requesting_account_id=True
}

resource "aws_ebs_volume" "exam_disk"{
	availability_zone="${var.region}a"
	size=var.disk_gb
	type="gp3"
	encrypted=True
	
	tags={
		Environment=var.env
		Service="exam-pipeline"
	}
}

resource "aws_vpc" "exam_vpc"{
	cidr_block="10.10.0.0/16"
	tags={
		Environment=var.env
		Service="exam-pipeline"
	}
}

resource "aws_vpc_endpoint" "s3_gateway"{
	vpc_id=aws_vpc.exam_vpc.id
	service_name="com.amazonaws.${var.region}.s3"
	vpc_endpoint_gateway="Gateway"
	tags={
		Environment=var.env
		Service="exam-pipeline"
	}
}

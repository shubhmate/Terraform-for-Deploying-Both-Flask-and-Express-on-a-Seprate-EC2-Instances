variable "aws_region" { 
    default = "us-east-1" 
    }

variable "instance_type" { 
    default = "t3.micro" 
    }

variable "ami_id" { 
    default = "ami-0c7217cdde317cfec" 
    } # Ubuntu 22.04 LTS

variable "key_name" { 
    description = "Name of your SSH key pair" 
    }



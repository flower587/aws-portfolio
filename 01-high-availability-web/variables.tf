variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project_name" {
  type    = string
  default = "ha-web"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))

  default = {
    public-a = {
      cidr = "10.0.11.0/24"
      az   = "ap-southeast-2a"
    }
    public-b = {
      cidr = "10.0.12.0/24"
      az   = "ap-southeast-2b"
    }
    private-a = {
      cidr = "10.0.21.0/24"
      az   = "ap-southeast-2a"
    }
    private-b = {
      cidr = "10.0.22.0/24"
      az   = "ap-southeast-2a"
    }
    private-c = {
      cidr = "10.0.23.0/24"
      az   = "ap-southeast-2b"
    }
    private-d = {
      cidr = "10.0.24.0/24"
      az   = "ap-southeast-2b"
    }
  }
}
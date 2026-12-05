resource "aws_db_subnet_group" "main" {
  name = "${var.project_name}-db-subnet-group"
  subnet_ids = [
    aws_subnet.main["private-b"].id,
    aws_subnet.main["private-d"].id
  ]
}

resource "aws_db_instance" "main" {
  identifier                  = "${var.project_name}-db"
  engine                      = "mysql"
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  storage_type                = "gp3"
  storage_encrypted           = true
  multi_az                    = true
  publicly_accessible         = false
  db_subnet_group_name        = aws_db_subnet_group.main.name
  vpc_security_group_ids      = [aws_security_group.rds.id]
  username                    = "admin"
  manage_master_user_password = true
  backup_retention_period     = 7
  skip_final_snapshot         = true
  deletion_protection         = false
}
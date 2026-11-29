# Newest Aurora PostgreSQL 16 release, plus its matching parameter group family
data "aws_rds_engine_version" "pg" {
  engine  = "aurora-postgresql"
  version = "16"
  latest  = true
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-data"
  subnet_ids = var.subnet_ids
}

resource "aws_security_group" "db" {
  name        = "${var.name}-db"
  description = "Aurora PostgreSQL"
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-db" }
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = var.app_sg_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

# Refuse any connection that isn't TLS
resource "aws_rds_cluster_parameter_group" "this" {
  name   = "${var.name}-pg"
  family = data.aws_rds_engine_version.pg.parameter_group_family

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }
}

resource "aws_rds_cluster" "this" {
  cluster_identifier              = "${var.name}-ehr"
  engine                          = "aurora-postgresql"
  engine_version                  = data.aws_rds_engine_version.pg.version_actual
  database_name                   = "ehr"
  master_username                 = "ehradmin"
  manage_master_user_password     = true
  master_user_secret_kms_key_id   = var.kms_key_arn
  storage_encrypted               = true
  kms_key_id                      = var.kms_key_arn
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.db.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this.name
  copy_tags_to_snapshot           = true
  apply_immediately               = true

  # Slice-only settings so destroy is clean; Prod keeps 35 days and deletion protection
  backup_retention_period = 1
  skip_final_snapshot     = true
  deletion_protection     = false

  tags = {
    DataClass    = "restricted"
    Compliance   = "hipaa"
    BackupPolicy = "daily-35d"
  }
}

# Writer in the first AZ, reader in the second; the reader is the failover target
resource "aws_rds_cluster_instance" "this" {
  count                = 2
  identifier           = "${var.name}-ehr-${count.index + 1}"
  cluster_identifier   = aws_rds_cluster.this.id
  instance_class       = var.instance_class
  engine               = aws_rds_cluster.this.engine
  engine_version       = aws_rds_cluster.this.engine_version
  db_subnet_group_name = aws_db_subnet_group.this.name
  availability_zone    = var.azs[count.index]
  publicly_accessible  = false
}

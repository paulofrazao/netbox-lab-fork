resource "aws_s3_bucket" "files" {
  bucket_prefix = "lab-files-"
  force_destroy = true
}

resource "aws_iam_role_policy" "s3_rw" {
  role = aws_iam_role.ssm_instance_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
      Resource = [aws_s3_bucket.files.arn, "${aws_s3_bucket.files.arn}/*"]
    }]
  })
}

# the lab bucket dies with every destroy, so the installer cache can live in one we don't manage
locals {
  installer_bucket = var.installer_bucket != "" ? var.installer_bucket : aws_s3_bucket.files.id
}

resource "aws_iam_role_policy" "installer_cache" {
  count = var.installer_bucket != "" ? 1 : 0
  role  = aws_iam_role.ssm_instance_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = ["arn:aws:s3:::${var.installer_bucket}/netbox-enterprise.tgz"]
      },
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = ["arn:aws:s3:::${var.installer_bucket}"]
      },
    ]
  })
}

output "bucket_name" {
  value = aws_s3_bucket.files.id
}

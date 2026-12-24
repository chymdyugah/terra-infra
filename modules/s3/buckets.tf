# resource "aws_s3_bucket" "audiomack-reporting" {
#   bucket = "audiomack-reporting"
  
# }

# resource "aws_s3_bucket_server_side_encryption_configuration" "audiomack-reporting_encryption" {
#   bucket = aws_s3_bucket.audiomack-reporting.id

#   rule {
#     apply_server_side_encryption_by_default {
#       sse_algorithm     = "AES256"
#     }
#   }
# }
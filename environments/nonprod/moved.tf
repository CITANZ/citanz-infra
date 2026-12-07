moved {
  from = aws_instance.website
  to   = module.website.aws_instance.website
}

moved {
  from = aws_eip.website
  to   = module.website.aws_eip.website
}

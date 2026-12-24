module "hyperrails-io-zone" {
  source  = "terraform-aws-modules/route53/aws"
  version = "6.4.0"

  name = "hyperrails.io"
  records = {
  }
}

module "hyperrail-io-zone" {
  source  = "terraform-aws-modules/route53/aws"
  version = "6.4.0"

  name = "hyperrail.io"
  records = {}
}

module "chymdy-co-zone" {
  source  = "terraform-aws-modules/route53/aws"
  version = "6.4.0"

  name = "chymdy.co"
  records = {
    "admin-api.chymdy.co" = {
      type = "CNAME"
      name = "admin-api"
      records = ["chymdy-admin-alb-1434496031.us-east-2.elb.amazonaws.com."]
      ttl = 300
    }
    "admin.chymdy.co" = {
      type = "CNAME"
      name = "admin"
      records = ["d23rgobwfbrxp6.cloudfront.net"]
      ttl = 500
    }
    "dev.admin.chymdy.co" = {
      type = "CNAME"
      name = "dev.admin"
      records = ["d6i7fgpwm72bq.cloudfront.net"]
      ttl = 300
    }
    "api.chymdy.co" = {
      type = "CNAME"
      name = "api"
      records = ["d-iy3gx5cd76.execute-api.us-east-2.amazonaws.com."]
      ttl = 300
    }
    "app.chymdy.co" = {
      type = "CNAME"
      name = "app"
      records = ["d2h36r9aswa5lz.cloudfront.net."]
      ttl = 300
    }
    "checkout.chymdy.co" = {
      type = "CNAME"
      name = "checkout"
      records = ["d2l33grbs5no7g.cloudfront.net."]
      ttl = 300
    }
    "dev-admin-api.chymdy.co" = {
      type = "CNAME"
      name = "dev-admin-api"
      records = ["${module.admin_alb.dns_name}."]
      ttl = 300
    }
    "dev-api.chymdy.co" = {
      type = "CNAME"
      name = "dev-api"
      records = ["d-rjjg17xwgh.execute-api.us-east-1.amazonaws.com."]
      ttl = 300
    }
    "_4ad086d1528fd06e0c77903c2b91196b.dev-status-api.chymdy.co." = {
      type = "CNAME"
      name = "_4ad086d1528fd06e0c77903c2b91196b.dev-status-api"
      records = ["_612fa865da0434ba3a0c284aa14f29a5.jkddzztszm.acm-validations.aws."]
      ttl = 300
    }
    "dev-status-api.chymdy.co" = {
      type = "CNAME"
      name = "dev-status-api"
      records = ["ecs-express-gateway-alb-e9e015e3-55156372.us-east-1.elb.amazonaws.com."]
      ttl = 300
    }
    "_c2ec32871f153ed2f26878148b58a282.status-api.chymdy.co." = {
      type = "CNAME"
      name = "_c2ec32871f153ed2f26878148b58a282.status-api"
      records = ["_7d47ba4a26b90f5767cb6e5e8094214c.jkddzztszm.acm-validations.aws."]
      ttl = 300
    }
    "status-api.chymdy.co" = {
      type = "CNAME"
      name = "status-api"
      records = ["ecs-express-gateway-alb-5cef3da6-1463912415.us-east-2.elb.amazonaws.com."]
      ttl = 300
    }
    "spotcoin.chymdy.co" = {
      type = "A"
      name = "spotcoin"
      records = ["100.49.186.198"]
      ttl = 300
    }
    "dev-case-api.chymdy.co" = {
      type = "CNAME"
      name = "dev-case-api"
      records = ["${module.case_mgt_alb.dns_name}."]
      ttl = 300
    }
    "dev-mcp.chymdy.co" = {
      type = "CNAME"
      name = "dev-mcp"
      records = ["${module.mcp_alb.dns_name}."]
      ttl = 300
    }
    "zongis.chymdy.co" = {
      type = "A"
      name = "zongis"
      records = ["3.134.233.238"]
      ttl = 300
    }
    "qube.chymdy.co" = {
      type = "A"
      name = "qube"
      records = ["18.226.29.211"]
      ttl = 300
    }
    "happyhour.chymdy.co" = {
      type = "A"
      name = "happyhour"
      records = ["100.49.186.198"]
      ttl = 300
    }
    "netbird.chymdy.co" = {
      type = "A"
      name = "netbird"
      records = ["18.226.196.160"]
      ttl = 300
    }
    "priv-admin.chymdy.co" = {
      type = "CNAME"
      name = "priv-admin"
      records = ["internal-chymdy-admin-private-alb-164753296.us-east-2.elb.amazonaws.com"]
      ttl = 300
    }
    "case-api.chymdy.co" = {
      type = "CNAME"
      name = "case-api"
      records = ["case-mgt-alb-5577456.us-east-2.elb.amazonaws.com"]
      ttl = 300
    }
    "siem.chymdy.co" = {
      type = "A"
      name = "siem"
      records = ["52.14.248.183"]
      ttl = 300
    }
  }
}

module "pavefinancial-org-zone" {
  source  = "terraform-aws-modules/route53/aws"
  version = "6.4.0"

  name = "pavefinancial.org"
  records = {}
}

module "pavefinancial-group-zone" {
  source  = "terraform-aws-modules/route53/aws"
  version = "6.4.0"

  name = "pavefinancial.group"
  records = {
    "pavefinancial.group_MX" = {
      type = "MX"
      full_name = "pavefinancial.group"
      records = ["1 smtp.google.com"]
      ttl = 300
    }
  }
}

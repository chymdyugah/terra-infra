resource "random_string" "rule_suffix" {
  length  = 6
  special = false
  upper   = false
}

locals {
  # byte_match_statement_rules = var.byte_match_statement_rules != null ? {
  #   for rule in flatten(var.byte_match_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-byte-match-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # geo_allowlist_statement_rules = var.geo_allowlist_statement_rules != null ? {
  #   for rule in flatten(var.geo_allowlist_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-geo-allowlist-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # geo_match_statement_rules = var.geo_match_statement_rules != null ? {
  #   for rule in flatten(var.geo_match_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-geo-match-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # ip_set_reference_statement_rules = var.ip_set_reference_statement_rules != null ? {
  #   for indx, rule in flatten(var.ip_set_reference_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-ip-set-reference-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # managed_rule_group_statement_rules = var.managed_rule_group_statement_rules != null ? {
  #   for rule in flatten(var.managed_rule_group_statement_rules) :
  #   lookup(rule, "name", null) != null ? rule.name : format("%s-managed-rule-group-%d", random_string.rule_suffix.result, rule.priority) => rule
  # } : {}

  rate_based_statement_rules = var.rate_based_statement_rules != null ? {
    for rule in flatten(var.rate_based_statement_rules) :
    format("%s-%s",
      lookup(rule, "name", null) != null ? rule.name : format("%s-rate-based-%d", random_string.rule_suffix.result, rule.priority),
      rule.action,
    ) => rule
  } : {}

  # rule_group_reference_statement_rules = var.rule_group_reference_statement_rules != null ? {
  #   for rule in flatten(var.rule_group_reference_statement_rules) :
  #   lookup(rule, "name", null) != null ? rule.name : format("%s-rule-group-reference-%d", random_string.rule_suffix.result, rule.priority) => rule
  # } : {}

  # regex_pattern_set_reference_statement_rules = var.regex_pattern_set_reference_statement_rules != null ? {
  #   for rule in flatten(var.regex_pattern_set_reference_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-regex-pattern-set-reference-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # regex_match_statement_rules = var.regex_match_statement_rules != null ? {
  #   for rule in flatten(var.regex_match_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-regex-match-statement-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # size_constraint_statement_rules = var.size_constraint_statement_rules != null ? {
  #   for rule in flatten(var.size_constraint_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-size-constraint-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # sqli_match_statement_rules = var.sqli_match_statement_rules != null ? {
  #   for rule in flatten(var.sqli_match_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-sqli-match-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # xss_match_statement_rules = var.xss_match_statement_rules != null ? {
  #   for rule in flatten(var.xss_match_statement_rules) :
  #   format("%s-%s",
  #     lookup(rule, "name", null) != null ? rule.name : format("%s-xss-match-%d", random_string.rule_suffix.result, rule.priority),
  #     rule.action,
  #   ) => rule
  # } : {}

  # nested_rule_group_statement_rules = {
  #   for rule in var.nested_statement_rules != null ? var.nested_statement_rules : [] : rule.name => {
  #     name              = rule.name
  #     priority          = rule.priority
  #     action            = rule.action
  #     visibility_config = rule.visibility_config

  #     statements = [
  #       for stmt in rule.statement.and_statement.statements : {
  #         label_match_statement    = stmt.type == "label_match_statement" ? try(jsondecode(stmt.statement), null) : null
  #         not_byte_match_statement = stmt.type == "not_byte_match_statement" ? try(jsondecode(stmt.statement), null) : null
  #         # This is now easily extensible with other types:
  #         # not_geo_match_statement = stmt.type == "not_geo_match" ? jsondecode(stmt.statement) : null
  #       }
  #     ]
  #   }
  # }

  default_custom_response_body_key = var.default_block_custom_response_body_key != null ? contains(keys(var.custom_response_body), var.default_block_custom_response_body_key) ? var.default_block_custom_response_body_key : null : null
}

resource "aws_wafv2_web_acl" "this" {
  name        = var.waf_name
  description = var.waf_description
  scope       = "REGIONAL"

  default_action {
    dynamic "allow" {
      for_each = var.default_action == "allow" ? [true] : []
      content {}
    }

    dynamic "block" {
      for_each = var.default_action == "block" ? [true] : []
      content {
        dynamic "custom_response" {
          for_each = var.default_block_response != null ? [true] : []
          content {
            response_code            = var.default_block_response
            custom_response_body_key = local.default_custom_response_body_key
          }
        }
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = var.cloudwatch_metrics_enabled
    metric_name                = var.waf_name
    sampled_requests_enabled   = true
  }

  dynamic "rule" {
    for_each = local.rate_based_statement_rules

    content {
      name     = rule.value.name
      priority = rule.value.priority

      action {
        dynamic "allow" {
          for_each = rule.value.action == "allow" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = rule.value.action == "block" ? [1] : []
          content {
            dynamic "custom_response" {
              for_each = lookup(rule.value, "custom_response", null) != null ? [rule.value.custom_response] : []
              content {
                response_code            = custom_response.value.response_code
                custom_response_body_key = lookup(custom_response.value, "custom_response_body_key", null)
                dynamic "response_header" {
                  for_each = lookup(custom_response.value, "response_header", null) != null ? [custom_response.value.response_header] : []
                  content {
                    name  = response_header.value.name
                    value = response_header.value.value
                  }
                }
              }
            }
          }
        }
        dynamic "count" {
          for_each = rule.value.action == "count" ? [1] : []
          content {}
        }
        dynamic "captcha" {
          for_each = rule.value.action == "captcha" ? [1] : []
          content {}
        }
      }

      statement {
        dynamic "rate_based_statement" {
          for_each = lookup(rule.value, "statement", null) != null ? [rule.value.statement] : []

          content {
            aggregate_key_type    = lookup(rate_based_statement.value, "aggregate_key_type", "IP")
            limit                 = rate_based_statement.value.limit
            evaluation_window_sec = lookup(rate_based_statement.value, "evaluation_window_sec", 300)

            dynamic "forwarded_ip_config" {
              for_each = lookup(rate_based_statement.value, "forwarded_ip_config", null) != null ? [rate_based_statement.value.forwarded_ip_config] : []

              content {
                fallback_behavior = forwarded_ip_config.value.fallback_behavior
                header_name       = forwarded_ip_config.value.header_name
              }
            }

            dynamic "scope_down_statement" {
              for_each = lookup(rate_based_statement.value, "scope_down_statement", null) != null ? [rate_based_statement.value.scope_down_statement] : []

              content {
                dynamic "byte_match_statement" {
                  for_each = lookup(scope_down_statement.value, "byte_match_statement", null) != null ? [scope_down_statement.value.byte_match_statement] : []

                  content {
                    positional_constraint = byte_match_statement.value.positional_constraint
                    search_string         = byte_match_statement.value.search_string

                    dynamic "field_to_match" {
                      for_each = lookup(byte_match_statement.value, "field_to_match", null) != null ? [byte_match_statement.value.field_to_match] : []

                      content {
                        dynamic "all_query_arguments" {
                          for_each = lookup(field_to_match.value, "all_query_arguments", null) != null ? [1] : []

                          content {}
                        }

                        dynamic "body" {
                          for_each = lookup(field_to_match.value, "body", null) != null ? [1] : []

                          content {}
                        }

                        dynamic "method" {
                          for_each = lookup(field_to_match.value, "method", null) != null ? [1] : []

                          content {}
                        }

                        dynamic "query_string" {
                          for_each = lookup(field_to_match.value, "query_string", null) != null ? [1] : []

                          content {}
                        }

                        dynamic "single_header" {
                          for_each = lookup(field_to_match.value, "single_header", null) != null ? [field_to_match.value.single_header] : []

                          content {
                            name = single_header.value.name
                          }
                        }

                        dynamic "single_query_argument" {
                          for_each = lookup(field_to_match.value, "single_query_argument", null) != null ? [field_to_match.value.single_query_argument] : []

                          content {
                            name = single_query_argument.value.name
                          }
                        }

                        dynamic "uri_path" {
                          for_each = lookup(field_to_match.value, "uri_path", null) != null ? [1] : []

                          content {}
                        }
                      }
                    }

                    dynamic "text_transformation" {
                      for_each = lookup(byte_match_statement.value, "text_transformation", null) != null ? [
                        for rule in byte_match_statement.value.text_transformation : {
                          priority = rule.priority
                          type     = rule.type
                      }] : []

                      content {
                        priority = text_transformation.value.priority
                        type     = text_transformation.value.type
                      }
                    }
                  }
                }

                # dynamic "regex_match_statement_rules" {
                #   for_each = lookup(scope_down_statement.value, "regex_match_statement", null) != null ? [scope_down_statement.value.regex_match_statement] : []

                #   content {
                #     positional_constraint = regex_match_statement.value.positional_constraint
                #     regex_string          = regex_match_statement.value.regex_string

                #     dynamic "field_to_match" {
                #       for_each = lookup(regex_match_statement.value, "field_to_match", null) != null ? [regex_match_statement.value.field_to_match] : []

                #       content {
                #         dynamic "all_query_arguments" {
                #           for_each = lookup(field_to_match.value, "all_query_arguments", null) != null ? [1] : []

                #           content {}
                #         }

                #         dynamic "body" {
                #           for_each = lookup(field_to_match.value, "body", null) != null ? [1] : []

                #           content {}
                #         }

                #         dynamic "method" {
                #           for_each = lookup(field_to_match.value, "method", null) != null ? [1] : []

                #           content {}
                #         }

                #         dynamic "query_string" {
                #           for_each = lookup(field_to_match.value, "query_string", null) != null ? [1] : []

                #           content {}
                #         }

                #         dynamic "single_header" {
                #           for_each = lookup(field_to_match.value, "single_header", null) != null ? [field_to_match.value.single_header] : []

                #           content {
                #             name = single_header.value.name
                #           }
                #         }

                #         dynamic "single_query_argument" {
                #           for_each = lookup(field_to_match.value, "single_query_argument", null) != null ? [field_to_match.value.single_query_argument] : []

                #           content {
                #             name = single_query_argument.value.name
                #           }
                #         }

                #         dynamic "uri_path" {
                #           for_each = lookup(field_to_match.value, "uri_path", null) != null ? [1] : []

                #           content {}
                #         }
                #       }
                #     }
                #   }
                # }
              }
            }
          }
        }
      }

      dynamic "visibility_config" {
        for_each = lookup(rule.value, "visibility_config", null) != null ? [rule.value.visibility_config] : []

        content {
          cloudwatch_metrics_enabled = lookup(visibility_config.value, "cloudwatch_metrics_enabled", true)
          metric_name                = visibility_config.value.metric_name
          sampled_requests_enabled   = lookup(visibility_config.value, "sampled_requests_enabled", true)
        }
      }

      dynamic "captcha_config" {
        for_each = lookup(rule.value, "captcha_config", null) != null ? [rule.value.captcha_config] : []

        content {
          immunity_time_property {
            immunity_time = captcha_config.value.immunity_time_property.immunity_time
          }
        }
      }

      dynamic "rule_label" {
        for_each = lookup(rule.value, "rule_label", null) != null ? rule.value.rule_label : []
        content {
          name = rule_label.value
        }
      }
    }
  }
  
}

resource "aws_wafv2_web_acl_association" "this" {
  for_each = toset(var.acl_association)

  resource_arn = each.value
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}

resource "aws_cloudwatch_log_group" "waf_acl_logs" {
  count = var.enable_logging ? 1:0

  log_group_class   = "STANDARD"
  name              = "aws-waf-logs-${var.waf_name}"
  retention_in_days = "365"
  skip_destroy      = "false"

  tags = var.tags
}

resource "aws_wafv2_web_acl_logging_configuration" "this" {
  count = var.enable_logging ? 1 : 0

  log_destination_configs = aws_cloudwatch_log_group.waf_acl_logs[*].arn
  resource_arn           = aws_wafv2_web_acl.this.arn

   dynamic "redacted_fields" {
    for_each = var.redacted_fields

    content {
      dynamic "method" {
        for_each = redacted_fields.value.method ? [true] : []
        content {}
      }

      dynamic "query_string" {
        for_each = redacted_fields.value.query_string ? [true] : []
        content {}
      }

      dynamic "uri_path" {
        for_each = redacted_fields.value.uri_path ? [true] : []
        content {}
      }

      dynamic "single_header" {
        for_each = lookup(redacted_fields.value, "single_header", null) != null ? toset(redacted_fields.value.single_header) : []
        content {
          name = single_header.value
        }
      }
    }
  }

  dynamic "logging_filter" {
    for_each = var.logging_filter != null ? [true] : []

    content {
      default_behavior = var.logging_filter.default_behavior

      dynamic "filter" {
        for_each = var.logging_filter.filter

        content {
          behavior    = filter.value.behavior
          requirement = filter.value.requirement

          dynamic "condition" {
            for_each = filter.value.condition

            content {
              dynamic "action_condition" {
                for_each = condition.value.action_condition != null ? [true] : []
                content {
                  action = condition.value.action_condition.action
                }
              }
              dynamic "label_name_condition" {
                for_each = condition.value.label_name_condition != null ? [true] : []
                content {
                  label_name = condition.value.label_name_condition.label_name
                }
              }
            }
          }
        }
      }
    }
  }
}

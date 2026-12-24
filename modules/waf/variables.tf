variable "waf_name" {
  type = string
}

variable "waf_description" {
  type = string
  default = ""
}

variable "default_action" {
  type = string
  default = "allow"
}

variable "default_block_response" {
  type        = string
  default     = null
  description = <<-DOC
    A HTTP response code that is sent when default block action is used. Only takes effect if default_action is set to `block`.
  DOC
  nullable    = true
}

variable "cloudwatch_metrics_enabled" {
  type = bool
  default = false
}

variable "rate_based_statement_rules" {
  type = list(object({
    name     = string
    priority = number
    action   = string
    captcha_config = optional(object({
      immunity_time_property = object({
        immunity_time = number
      })
    }), null)
    rule_label = optional(list(string), null)
    custom_response = optional(object({
      response_code            = string
      custom_response_body_key = optional(string, null)
      response_header = optional(object({
        name  = string
        value = string
      }), null)
    }), null)
    statement = object({
      limit                 = number
      aggregate_key_type    = string
      evaluation_window_sec = optional(number)
      forwarded_ip_config = optional(object({
        fallback_behavior = string
        header_name       = string
      }), null)
      scope_down_statement = optional(object({
        byte_match_statement = object({
          positional_constraint = string
          search_string         = string
          field_to_match = object({
            all_query_arguments   = optional(bool)
            body                  = optional(bool)
            method                = optional(bool)
            query_string          = optional(bool)
            single_header         = optional(object({ name = string }))
            single_query_argument = optional(object({ name = string }))
            uri_path              = optional(bool)
          })
          text_transformation = list(object({
            priority = number
            type     = string
          }))
        })
        # regex_match_statement = optional(object({
        #   regex_string = string
        #   field_to_match = object({
        #     all_query_arguments   = optional(bool)
        #     body                  = optional(bool)
        #     method                = optional(bool)
        #     query_string          = optional(bool)
        #     single_header         = optional(object({ name = string }))
        #     single_query_argument = optional(object({ name = string }))
        #     uri_path              = optional(bool)
        #   })
        #   text_transformation = list(object({
        #     priority = number
        #     type     = string
        #   }))
        # }), null)
      }))
      visibility_config = optional(object({
        cloudwatch_metrics_enabled = optional(bool)
        metric_name                = string
        sampled_requests_enabled   = optional(bool)
      }), null)
    })
  }))
  default     = null
  description = <<-DOC
    A rate-based rule tracks the rate of requests for each originating IP address,
    and triggers the rule action when the rate exceeds a limit that you specify on the number of requests in any 5-minute time span.

    action:
      The action that AWS WAF should take on a web request when it matches the rule's statement.
    name:
      A friendly name of the rule.
    priority:
      If you define more than one Rule in a WebACL,
      AWS WAF evaluates each request against the rules in order based on the value of priority.
      AWS WAF processes rules with lower priority first.

    captcha_config:
     Specifies how AWS WAF should handle CAPTCHA evaluations.

     immunity_time_property:
       Defines custom immunity time.

       immunity_time:
       The amount of time, in seconds, that a CAPTCHA or challenge timestamp is considered valid by AWS WAF. The default setting is 300.

    rule_label:
       A List of labels to apply to web requests that match the rule match statement

    custom_response:
      Defines a custom response for the web request. Only valid when action is set to 'block'.

      response_code:
        The HTTP status code to return to the client. For rate limiting, use "429" for "Too Many Requests".
      custom_response_body_key:
        References a key defined in custom_response_body to use as the response body.
      response_header:
        The name and value of a custom header to add to the response.

    statement:
      aggregate_key_type:
         Setting that indicates how to aggregate the request counts.
         Possible values include: `FORWARDED_IP` or `IP`
      limit:
        The limit on requests per 5-minute period for a single originating IP address.
      evaluation_window_sec:
        The amount of time, in seconds, that AWS WAF should include in its request counts, looking back from the current time.
        Valid values are 60, 120, 300, and 600. Defaults to 300 (5 minutes).
      forwarded_ip_config:
        fallback_behavior:
          The match status to assign to the web request if the request doesn't have a valid IP address in the specified position.
          Possible values: `MATCH`, `NO_MATCH`
        header_name:
          The name of the HTTP header to use for the IP address.
      byte_match_statement:
        field_to_match:
          Part of a web request that you want AWS WAF to inspect.
        positional_constraint:
          Area within the portion of a web request that you want AWS WAF to search for search_string.
          Valid values include the following: `EXACTLY`, `STARTS_WITH`, `ENDS_WITH`, `CONTAINS`, `CONTAINS_WORD`.
        search_string:
          String value that you want AWS WAF to search for.
          AWS WAF searches only in the part of web requests that you designate for inspection in `field_to_match`.
          The maximum length of the value is 50 bytes.
        text_transformation:
          Text transformations eliminate some of the unusual formatting that attackers use in web requests in an effort to bypass detection.
          See https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl#text-transformation

    visibility_config:
      Defines and enables Amazon CloudWatch metrics and web request sample collection.

      cloudwatch_metrics_enabled:
        Whether the associated resource sends metrics to CloudWatch.
      metric_name:
        A friendly name of the CloudWatch metric.
      sampled_requests_enabled:
        Whether AWS WAF should store a sampling of the web requests that match the rules.
  DOC
}

variable "default_block_custom_response_body_key" {
  type        = string
  default     = null
  description = <<-DOC
    References the default response body that you want AWS WAF to return to the web request client.
    This must reference a key defined in a custom_response_body block of this resource.
    Only takes effect if default_action is set to `block`.
  DOC
  nullable    = true
}

variable "custom_response_body" {
  type = map(object({
    content      = string
    content_type = string
  }))

  description = <<-DOC
    Defines custom response bodies that can be referenced by custom_response actions.
    The map keys are used as the `key` attribute which is a unique key identifying the custom response body.
    content:
      Payload of the custom response.
      The response body can be plain text, HTML or JSON and cannot exceed 4KB in size.
    content_type:
      Content Type of Response Body.
      Valid values are `TEXT_PLAIN`, `TEXT_HTML`, or `APPLICATION_JSON`.
  DOC
  default     = {}
  nullable    = false
}

variable "acl_association" {
  type = list(string)
  default = []
}

variable "enable_logging" {
  type = bool
  default = true
}

variable "tags" {
  type = map(string)
  default = null
}


variable "logging_filter" {
  type = object({
    default_behavior = string
    filter = list(object({
      behavior    = string
      requirement = string
      condition = list(object({
        action_condition = optional(object({
          action = string
        }), null)
        label_name_condition = optional(object({
          label_name = string
        }), null)
      }))
    }))
  })
  default     = null
  description = <<-DOC
    A configuration block that specifies which web requests are kept in the logs and which are dropped.
    You can filter on the rule action and on the web request labels that were applied by matching rules during web ACL evaluation.
  DOC
}

variable "redacted_fields" {
  type = map(object({
    method        = optional(bool, false)
    uri_path      = optional(bool, false)
    query_string  = optional(bool, false)
    single_header = optional(list(string), null)
  }))
  default     = {}
  description = <<-DOC
    The parts of the request that you want to keep out of the logs.
    You can only specify one of the following: `method`, `query_string`, `single_header`, or `uri_path`

    method:
      Whether to enable redaction of the HTTP method.
      The method indicates the type of operation that the request is asking the origin to perform.
    uri_path:
      Whether to enable redaction of the URI path.
      This is the part of a web request that identifies a resource.
    query_string:
      Whether to enable redaction of the query string.
      This is the part of a URL that appears after a `?` character, if any.
    single_header:
      The list of names of the query headers to redact.
  DOC
  nullable    = false
}

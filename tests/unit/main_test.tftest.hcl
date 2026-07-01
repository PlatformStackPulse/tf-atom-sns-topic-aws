# Unit Tests for tf-atom-sns-topic-aws
#
# These tests use a mock AWS provider — no real AWS calls are made (plan-only).
# Run with:         terraform init -backend=false && terraform test
# Run verbose:      terraform test -verbose
# Run specific:     terraform test -run "creates_when_enabled"

mock_provider "aws" {}

variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"
}

# ---------------------------------------------------------------------------
# Test: Module creates an SNS topic when enabled
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled == true by default"
  }

  assert {
    condition     = length(aws_sns_topic.this) == 1
    error_message = "Exactly one SNS topic should be planned when enabled"
  }

  assert {
    condition     = aws_sns_topic.this[0].name == "eg-test-thing"
    error_message = "SNS topic name should be the tf-label id 'eg-test-thing'"
  }
}

# ---------------------------------------------------------------------------
# Test: FIFO topic name gets the .fifo suffix
# ---------------------------------------------------------------------------
run "fifo_topic_suffix" {
  command = plan

  variables {
    fifo_topic = true
  }

  assert {
    condition     = aws_sns_topic.this[0].name == "eg-test-thing.fifo"
    error_message = "FIFO topic name should end with .fifo"
  }

  assert {
    condition     = aws_sns_topic.this[0].fifo_topic == true
    error_message = "fifo_topic attribute should be true"
  }
}

# ---------------------------------------------------------------------------
# Test: When disabled, no resources are created
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.arn == null
    error_message = "arn output must be null when the module is disabled"
  }

  assert {
    condition     = length(aws_sns_topic.this) == 0
    error_message = "No SNS topic should be planned when disabled"
  }
}

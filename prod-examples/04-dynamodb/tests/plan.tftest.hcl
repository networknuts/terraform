mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
}

run "recoverable_orders" {
  command = plan
  assert {
    condition = (
      aws_dynamodb_table.orders.deletion_protection_enabled &&
      aws_dynamodb_table.orders.point_in_time_recovery[0].enabled &&
      aws_dynamodb_table.orders.billing_mode == "PAY_PER_REQUEST" &&
      aws_dynamodb_table.orders.hash_key == "customer_id" &&
      aws_dynamodb_table.orders.range_key == "order_id"
    )
    error_message = "Preserve recovery settings and customer/order key design."
  }
}

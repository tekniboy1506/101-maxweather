data "aws_partition" "current" {}

locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "iam"
    },
    var.tags
  )

  # Fixed by the aws-load-balancer-controller Helm chart's defaults -- this is
  # where its ServiceAccount lives once installed, so the IRSA trust policy
  # below has to match exactly.
  alb_controller_namespace       = "kube-system"
  alb_controller_service_account = "aws-load-balancer-controller"

  # Fixed by the amazon-cloudwatch-observability EKS add-on -- it provisions
  # both the CloudWatch Agent and Fluent Bit pods under these two
  # ServiceAccounts in the amazon-cloudwatch namespace, and both need to
  # assume this same role.
  cloudwatch_agent_namespace        = "amazon-cloudwatch"
  cloudwatch_agent_service_accounts = ["cloudwatch-agent", "fluent-bit"]

  # Where the max-weather app Deployment's ServiceAccount lives -- the k8s
  # manifests have to match this exactly for the trust policy below to work.
  app_namespace       = "max-weather"
  app_service_account = "max-weather-api"
}

resource "aws_iam_policy" "alb_controller" {
  name        = "${var.project_name}-${var.environment}-alb-controller"
  description = "Permissions for the AWS Load Balancer Controller to manage ALBs/NLBs on behalf of Kubernetes Ingress/Service resources."
  policy      = file("${path.module}/policies/aws-load-balancer-controller-policy.json")

  tags = local.common_tags
}

data "aws_iam_policy_document" "alb_controller_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:sub"
      values   = ["system:serviceaccount:${local.alb_controller_namespace}:${local.alb_controller_service_account}"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "alb_controller" {
  name               = "${var.project_name}-${var.environment}-alb-controller"
  assume_role_policy = data.aws_iam_policy_document.alb_controller_assume_role.json

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "alb_controller" {
  role       = aws_iam_role.alb_controller.name
  policy_arn = aws_iam_policy.alb_controller.arn
}

# ---------------------------------------------------------------------------
# CloudWatch Observability add-on (Container Insights + Fluent Bit log
# shipping) IRSA role. The policy is AWS-managed, so no vendored JSON needed
# here (unlike the ALB controller above).
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "cloudwatch_agent_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:sub"
      values = [
        for sa in local.cloudwatch_agent_service_accounts :
        "system:serviceaccount:${local.cloudwatch_agent_namespace}:${sa}"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cloudwatch_agent" {
  name               = "${var.project_name}-${var.environment}-cloudwatch-agent"
  assume_role_policy = data.aws_iam_policy_document.cloudwatch_agent_assume_role.json

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.cloudwatch_agent.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# ---------------------------------------------------------------------------
# max-weather app IRSA role -- lets the app pod fetch the Google Geocoding
# API key from Secrets Manager at startup instead of it living in a
# ConfigMap/image. Scoped to just that one secret ARN, nothing broader.
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "app_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:sub"
      values   = ["system:serviceaccount:${local.app_namespace}:${local.app_service_account}"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = "${var.project_name}-${var.environment}-app"
  assume_role_policy = data.aws_iam_policy_document.app_assume_role.json

  tags = local.common_tags
}

data "aws_iam_policy_document" "app_secrets_access" {
  statement {
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = [var.google_api_key_secret_arn]
  }
}

resource "aws_iam_policy" "app_secrets_access" {
  name        = "${var.project_name}-${var.environment}-app-secrets-access"
  description = "Least-privilege read access to the single Google API key secret -- nothing broader."
  policy      = data.aws_iam_policy_document.app_secrets_access.json

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "app_secrets_access" {
  role       = aws_iam_role.app.name
  policy_arn = aws_iam_policy.app_secrets_access.arn
}

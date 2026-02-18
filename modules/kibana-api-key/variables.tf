variable "role_descriptors" {
  type = map(object({
    cluster = list(string)
    index = list(object({
      names      = list(string)
      privileges = list(string)
    }))
  }))

  description = "Role descriptors for the API key"
}

variable "name" {
  description = "The name of the API key"
  type        = string
}

variable "expiration" {
  description = "Optional expiration for the API key"
  type        = string
  default     = null
}

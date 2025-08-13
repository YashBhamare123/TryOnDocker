target "common-base" {
  context = "official-templates/base"
  dockerfile = "Dockerfile"
  platforms = ["linux/amd64"]
  contexts = {
    scripts = "toolkit"
    proxy   = "toolkit/proxy"
    logo    ="toolkit"
  }
}

target "cuda12.4.1" {
  inherits = ["common-base"]
  tags = [
    "yashbhamare123/runpod:tryon",
  ]
  args = {
    BASE_IMAGE = "nvidia/cuda:12.4.1-base-ubuntu22.04"
  }
}


# the line we change to make ci run
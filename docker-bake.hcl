target "common-base" {
  context = "./"
  dockerfile = "Dockerfile"
  platforms = ["linux/amd64"]
  contexts = {
    scripts = "toolkit"
    proxy   = "toolkit/proxy"
    logo    ="toolkit"
  }
}

target "cuda" {
  inherits = ["common-base"]
  tags = [
    "yashbhamare123/runpod:tryonv2",
  ]
  args = {
    BASE_IMAGE = "nvidia/cuda:12.4.1-base-ubuntu22.04"
  }
}


# the line we change to make ci run
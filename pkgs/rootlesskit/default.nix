{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "rootlesskit";
  version = "3.4.0";

  src = fetchFromGitHub {
    owner = "rootless-containers";
    repo = "rootlesskit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YOVUj5XuZrkNnCub223bafa873sXrz7wfHvgBOUMvJ8=";
  };

  vendorHash = "sha256-IY9dj0juFfTXmi+01RY3G+WXi5cO/idcdvSUmWAJ/kY=";

  meta = {
    homepage = "https://github.com/rootless-containers/rootlesskit";
    description = ''Kind of Linux-native "fake root" utility, made for mainly running Docker and Kubernetes as an unprivileged user'';
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})

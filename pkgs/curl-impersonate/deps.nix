# Pinned third-party sources from upstream's CMakeLists.txt (and
# scripts/build-libidn2.sh), keyed by the CMake URL variable they replace.
{ fetchurl }:

{
  CURL_URL = fetchurl {
    url = "https://github.com/curl/curl/archive/curl-8_23_0.tar.gz";
    hash = "sha256-0GBdWIMSTvWuZMbSswfhQXxIKzYlg7V0kf3zfZqZp5I=";
  };

  BROTLI_URL = fetchurl {
    url = "https://github.com/google/brotli/archive/refs/tags/v1.2.1.tar.gz";
    hash = "sha256-mNNdEaeNxFOuu30Qw3SPP3P/eMgmfA3Gl7hjH2e/fo8=";
  };

  BORINGSSL_URL = fetchurl {
    url = "https://github.com/google/boringssl/archive/156c7b75ae9b8c3b3f847acf264f17594c3859fb.zip";
    hash = "sha256-RQ4WmyhGl8bq/lI8t2efQiH74aCZP3c6VmwzsYh2KEQ=";
  };

  NGHTTP2_URL = fetchurl {
    url = "https://github.com/nghttp2/nghttp2/releases/download/v1.63.0/nghttp2-1.63.0.tar.bz2";
    hash = "sha256-YHsXRVTSKoKLxTLR1zT+D3KbXV7SB/LxLpamLoPynFU=";
  };

  NGTCP2_URL = fetchurl {
    url = "https://github.com/ngtcp2/ngtcp2/releases/download/v1.20.0/ngtcp2-1.20.0.tar.bz2";
    hash = "sha256-hx7JethoA88xKQGww5Ow7nAWPiWofJsolNEjQ0HOTpc=";
  };

  NGHTTP3_URL = fetchurl {
    url = "https://github.com/ngtcp2/nghttp3/releases/download/v1.15.0/nghttp3-1.15.0.tar.bz2";
    hash = "sha256-xsSRpSgEgUCY5EZjDm78RZr8DT2nlS/+bL3As/mbK2I=";
  };

  ZLIB_URL = fetchurl {
    url = "https://github.com/madler/zlib/releases/download/v1.4/zlib-1.4.tar.gz";
    hash = "sha256-At0Vl4NnenScBK290CtVuKK8x+BU9Rt2tUkZmpFq1YQ=";
  };

  ZSTD_URL = fetchurl {
    url = "https://github.com/facebook/zstd/releases/download/v1.6.0/zstd-1.6.0.tar.gz";
    hash = "sha256-K6WZrioleXYnjn5x6ZhDOjh7/Riqe3hngin9XYT16bg=";
  };

  CARES_URL = fetchurl {
    url = "https://github.com/c-ares/c-ares/releases/download/v1.34.9/c-ares-1.34.9.tar.gz";
    hash = "sha256-k2S3ChLrWaBoMPtIjZNX+QEA3/DZiyPqNZOhg9Q+by8=";
  };

  libidn2 = fetchurl {
    url = "mirror://gnu/libidn/libidn2-2.3.7.tar.gz";
    hash = "sha256-TCGnkbYQuVGbnQ4SuAl78vNZsS+N2SZHYRqSnmv9fWQ=";
  };
}

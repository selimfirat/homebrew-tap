class Pysad < Formula
  desc "C11 and C++20 streaming anomaly detection SDK from PySAD (zero Python dependency)"
  homepage "https://github.com/selimfirat/pysad"
  license "BSD-3-Clause"
  version "0.10.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/selimfirat/pysad/releases/download/v0.10.0/pysad-c-sdk-macos-arm64.tar.gz"
      sha256 "dc0c700af88156c5b7b897c523d84fcb07875605e26b61a54b332994d495b4c5"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/selimfirat/pysad/releases/download/v0.10.0/pysad-c-sdk-linux-x86_64.tar.gz"
      sha256 "db0a61457a0cfe1b59f2e0ded3e1a07f8b62cd227be32e8c01832248c37288ca"
    end
    on_arm do
      url "https://github.com/selimfirat/pysad/releases/download/v0.10.0/pysad-c-sdk-linux-aarch64.tar.gz"
      sha256 "8bdd1e1824c51a30065634a9b96d80ca34957b730d93dd6ba7d33fd1d8a7ebac"
    end
  end

  def install
    include.install Dir["include/*"]
    lib.install "lib/libpysad.a"
    (lib/"cmake/pysad").install "cmake/pysadConfig.cmake"
    if File.exist?("lib/pkgconfig/pysad.pc")
      inreplace "lib/pkgconfig/pysad.pc", /^prefix=.*/, "prefix=#{opt_prefix}"
      (lib/"pkgconfig").install "lib/pkgconfig/pysad.pc"
    end
    pkgshare.install "examples"
  end

  test do
    assert_path_exists lib/"pkgconfig/pysad.pc"
    (testpath/"smoke.cpp").write <<~CPP
      #include <pysad.hpp>
      #include <cassert>
      #include <cmath>
      #include <vector>
      int main() {
        auto det = pysad::Detector::teda();
        std::vector<double> x = {0.0, 0.1, 0.0};
        assert(std::isfinite(det.fit_score_partial(x)));
        return 0;
      }
    CPP
    libs = OS.mac? ? %w[-framework Security -framework CoreFoundation -lm] : %w[-lpthread -ldl -lm]
    system ENV.cxx, "-std=c++20", "smoke.cpp", "-I#{include}", "#{lib}/libpysad.a", *libs, "-o", "smoke"
    system "./smoke"
  end
end

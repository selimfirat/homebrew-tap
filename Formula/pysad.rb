class Pysad < Formula
  desc "C11 and C++20 streaming anomaly detection SDK from PySAD (zero Python dependency)"
  homepage "https://github.com/selimfirat/pysad"
  license "BSD-3-Clause"
  version "0.10.1"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/selimfirat/pysad/releases/download/v0.10.1/pysad-c-sdk-macos-arm64.tar.gz"
      sha256 "4ec6651747a4d5aef66050a983a68aa284f586b8c97e88fdce8a563ee5d67150"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/selimfirat/pysad/releases/download/v0.10.1/pysad-c-sdk-linux-x86_64.tar.gz"
      sha256 "f65139d13a1e761e17f7e0e7a6a3a815a0a38f0dd96e3d5ddf73a1c82d7f2ddc"
    end
    on_arm do
      url "https://github.com/selimfirat/pysad/releases/download/v0.10.1/pysad-c-sdk-linux-aarch64.tar.gz"
      sha256 "e14546eb5060f635113fc49eb19d4ad9adc07affc6a33f8ebfe59424c29424d1"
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

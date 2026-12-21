#include <Rcpp.h>
#include <algorithm>
#include <cmath>
#include <functional>
#include <queue>
#include <vector>

// [[Rcpp::export(rng = false)]]
Rcpp::NumericVector cmedian_cpp(const Rcpp::NumericVector& x) {
  const R_xlen_t n = x.size();
  Rcpp::NumericVector out = Rcpp::no_init(n);
  std::priority_queue<double> lower;
  std::priority_queue<double, std::vector<double>, std::greater<double>> upper;

  for (R_xlen_t i = 0; i < n; ++i) {
    const double value = x[i];
    if (Rcpp::NumericVector::is_na(value)) {
      std::fill(out.begin() + i, out.end(), NA_REAL);
      break;
    }

    if (lower.empty() || value <= lower.top()) {
      lower.push(value);
    } else {
      upper.push(value);
    }

    // Keep the extra value in the lower half for odd-length prefixes.
    if (lower.size() > upper.size() + 1) {
      upper.push(lower.top());
      lower.pop();
    } else if (upper.size() > lower.size()) {
      lower.push(upper.top());
      upper.pop();
    }

    if (lower.size() == upper.size()) {
      // Halve separately only on overflow to preserve subnormal values.
      const double sum = lower.top() + upper.top();
      out[i] = std::isinf(sum) ? lower.top() / 2 + upper.top() / 2 : sum / 2;
    } else {
      out[i] = lower.top();
    }
  }

  return out;
}

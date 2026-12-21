test_that("cmedian returns a double median for each prefix of a numeric vector", {
  inputs <- list(numeric(), 5L, 1:6, 6:1, c(4, -2, 4, 0.5, 3, -2, 9))

  expected <- purrr::map(inputs, function(x) {
    purrr::map_dbl(seq_along(x), function(i) stats::median(x[seq_len(i)]))
  })

  expect_identical(purrr::map(inputs, cmedian), expected)
})

test_that("cmedian returns NA from the first missing value onward", {
  expect_identical(cmedian(c(4, 1, NA, 8, 3)), c(4, 2.5, NA, NA, NA))
  expect_identical(cmedian(c(NaN, 2, 3)), rep(NA_real_, 3))
  expect_identical(cmedian(c(2L, NA_integer_, 1L)), c(2, NA, NA))
})

test_that("cmedian averages extreme middle values without overflowing", {
  large <- .Machine$double.xmax
  expect_identical(cmedian(c(large, large)), c(large, large))
  expect_identical(cmedian(c(-large, -large)), c(-large, -large))
  expect_identical(cmedian(c(-Inf, Inf, 1, Inf)), c(-Inf, NaN, 1, Inf))
})

test_that("cmedian preserves subnormal values when averaging", {
  tiny <- .Machine$double.xmin * .Machine$double.eps
  expect_identical(cmedian(c(tiny, tiny)), c(tiny, tiny))
})

test_that("cmedian rejects nonnumeric data before coercion", {
  expect_error(cmedian(factor(c("low", "high"))), "numeric or logical vector")
  expect_error(cmedian(c("1", "2")), "numeric or logical vector")
})

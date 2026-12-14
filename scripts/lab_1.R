#Creating functions to measure time
tic <- function() {
  tic_start <<- base::Sys.time()
}

toc <- function() {
  dt <- base::difftime(base::Sys.time(), tic_start)
  dt <- round(dt, digits = 1L)
  message(paste(format(dt), "since tic()"))
}


#Testing the functions
tic() #Starts the timer and saves it in global variable
Sys.sleep(1.5)
toc() #Measures has passed since then

Sys.sleep(4.0)
toc()


#Testing it with a slow function
#Sums a vector very slowly
slow_sum <- function(x) {
  sum <- 0
  for (value in x) {
    Sys.sleep(1.0) ## one-second slowdown per value
    sum <- sum + value
  }
  sum
}

tic()
y <- slow_sum(1:10)
y
toc()

#Using future to speed up computation
library(future)

#This will take 10 seconds to run
tic()
f <- future(slow_sum(1:10))
y <- value(f)
toc()

tic()
f <- future(slow_sum(1:10))
toc()
y <- value(f)
toc()
y
toc()

#The function did NOT run faster, even if we used future, even if we called future. This is because we have only one worker and there is
#nowhere to send stuff to

plan(multisession, workers = 2) #We will use 2 workers and rerun the above example

tic()
f <- future(slow_sum(1:10))
toc()
y <- value(f)
toc()

#Here the future is not blocking. The computation still takes 10 seconds because the computation will take 10 seconds regardless of what
#machine we send it to

#But

#We have our session and 2 backgroung workers
tic()
fa <- future(slow_sum(1:5)) #not blocking
toc()
fb <- future(slow_sum(6:10)) #not blocking
toc()
y <- value(fa) + value(fb) #blocking
toc()
y
toc()


tic()
xs <- list(1:5, 6:10, 11:15, 16:20)
ys <- list()
for (ii in seq_along(xs)) {
  message(paste0("Iteration ", ii))
  ys[[ii]] <- slow_sum(xs[[ii]])
}
message("Done")
print(ys)

ys <- unlist(ys)
ys

y <- sum(ys)
y
toc()


library(future)
plan(multisession, workers = 4)

tic()
xs <- list(1:5, 6:10, 11:15, 16:20)
ys <- list()
for (ii in seq_along(xs)) {
  message(paste0("Iteration ", ii))
  ys[[ii]] <- future(slow_sum(xs[[ii]]))
}
message("Done")
toc()
ys <- value(ys)
print(ys)

ys <- unlist(ys)
ys

y <- sum(ys)
y
toc()


library(future)
plan(multisession, workers = 3)

tic()
xs <- list(1:5, 6:10, 11:15, 16:20)
ys <- list()
for (ii in seq_along(xs)) {
  message(paste0("Iteration ", ii))
  ys[[ii]] <- future(slow_sum(xs[[ii]]))
  toc()
}
message("Done")

ys <- value(ys)
print(ys)

ys <- unlist(ys)
ys

y <- sum(ys)
y
toc()

library(future)

plan(multisession, workers = 4)

tic()
parallel_lapply <- function(x, FUN, ...) {
  x <- lapply(x, function(.x) {
    future(FUN(.x, ...))
  })

  return(value(x))
}

xs <- list(1:5, 6:10, 11:15, 16:20)

tic()
ys <- parallel_lapply(xs, slow_sum)
ys <- unlist(ys)
y <- sum(ys)
y
toc()

#It's blocking because I call value in it, but it still works and successfully parallelizes stuff!!!

library(progressify)
library(futurize)
handlers("cli", global = TRUE)

plan(multisession, workers = 4)

## sequential baseline
t_seq <- system.time({
  y <- sum(unlist(lapply(xs, slow_sum)))
})

## parallel, one pipe
t_fz <- system.time({
  y <- lapply(xs, slow_sum) |> futurize() |> unlist() |> sum()
})

t_seq
t_fz

ys <- lapply(xs, slow_sum) |> progressify() |> futurize()

## then try the tutorial handler
handlers("tutorial", global = TRUE)
ys <- lapply(xs, slow_sum) |> progressify() |> futurize()

#We have a progress bar!!!

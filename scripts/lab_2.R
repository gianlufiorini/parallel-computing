library(future)
library(futurize)
library(progressr)

x <- "1.2"
y <- log(x) #We get an error message

f <- future(log(x)) #We do not get an error message...

y <- value(f) #Until we call the value

y <- value(f) #Error even if we call it again


library(purrr)

xs <- list("1.2", 42, 3.14)
y <- map_dbl(xs, log)
#Provides the error

library(furrr)
plan(multisession, workers = 4)

xs <- list("1.2", 42, 3.14)
y <- future_map_dbl(xs, log) #Future version of the map_dbl function which produces an error message


library(parallel)

xs <- list("1.2", 42)
#Old ways of parallelization are not possible in positron since it may crash the program.
ys <- mclapply(xs, log)
print(ys)

library(parallel)
workers <- makeCluster(4)

xs <- list("1.2", 42)
ys <- parLapply(xs, log, cl = workers)
print(ys)

stopCluster(workers)


library(furrr)
plan(multisession, workers = 4)

xs <- list(42, -1.2, 3.14)
ys <- future_map(xs, log)
ys

rm(ys)
library(parallel)
xs <- list(42, -1.2, 3.14)
ys <- mclapply(xs, log)
ys

library(parallel)
workers <- makeCluster(4)
xs <- list(42, -1.2, 3.14)
ys <- parLapply(xs, log, cl = workers)
ys
stopCluster(workers)

#During parallel computing we would like our program to relay any error or warning that is produced

#### Randomness ####
#The seed must be set inside the futurize function to make things reproducible

#If the tasks are very small parallelization may not be worth it because the time to transfer tasks from main session to workers
#may end up being more time consuming than the actual execution of task.

#One solution to this could be chunking, i.e. I group small tasks in chunks treating them as one larger task. Chunked tasks are sent
#concurrently so that I only have to transfer once rather than several times.

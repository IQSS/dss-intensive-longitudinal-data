# Run from the project directory with the weekly intimacy data in data/.
library(lcmm)
time <- read.csv("data/weekly-intimacy.csv")

## ---- fit-lcga1
set.seed(2002)
lcga1 <- hlme(intimacy ~ 1 + time01, subject = "id", ng = 1, data = time,
              cor = "AR-time")

summary(lcga1)

## ---- fit-lcga2
lcga2 <- gridsearch(rep = 100, maxiter = 100, minit = lcga1,
                    m = hlme(intimacy ~ 1 + time01, subject = "id",
                             ng = 2, data = time, mixture = ~ time01,
                             B = lcga1, cor = "AR-time"))
summary(lcga2)

## ---- fit-lcga3
lcga3 <- gridsearch(rep = 100, maxiter = 100, minit = lcga1,
                    m = hlme(intimacy ~ 1 + time01, subject = "id",
                             ng = 3, data = time, mixture = ~ time01,
                             B = lcga1, cor = "AR-time"))

summary(lcga3)

## ---- fit-lcga4
lcga4 <- gridsearch(rep = 100, maxiter = 100, minit = lcga1,
                    m = hlme(intimacy ~ 1 + time01, subject = "id",
                             ng = 4, data = time, mixture = ~ time01,
                             B = lcga1, cor = "AR-time"))

summary(lcga4)

## ---- fitted-models-lcga
list(lcga1 = lcga1, lcga2 = lcga2, lcga3 = lcga3, lcga4 = lcga4)

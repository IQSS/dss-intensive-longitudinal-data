# Run from the project directory with the weekly intimacy data in data/.
library(lcmm)
time <- read.csv("data/weekly-intimacy.csv")

## ---- fit-gmm2-1
set.seed(2002)

gmm2_1 <- hlme(intimacy ~ 1 + time01, subject = "id",
               random = ~1 + time01, ng = 1, data = time, cor = "AR-time")

summary(gmm2_1)

## ---- fit-gmm2-2
gmm2_2 <- gridsearch(rep = 100, maxiter = 100, minit = gmm2_1,
                     m = hlme(intimacy ~ 1 + time01, subject = "id",
                              random = ~1 + time01, ng = 2, data = time,
                              mixture = ~ time01,
                              B = gmm2_1, cor = "AR-time", nwg = TRUE))
summary(gmm2_2)

## ---- fit-gmm2-3
gmm2_3 <- gridsearch(rep = 100, maxiter = 100, minit = gmm2_1,
                     m = hlme(intimacy ~ 1 + time01, subject = "id",
                              random = ~1 + time01, ng = 3, data = time,
                              mixture = ~ time01,
                              B = gmm2_1, cor = "AR-time", nwg = TRUE))

summary(gmm2_3)

## ---- fit-gmm2-4
gmm2_4 <- gridsearch(rep = 100, maxiter = 100, minit = gmm2_1,
                     m = hlme(intimacy ~ 1 + time01, subject = "id",
                              random = ~1 + time01, ng = 4, data = time,
                              mixture = ~ time01,
                              B = gmm2_1, cor = "AR-time", nwg = TRUE))

summary(gmm2_4)

## ---- fitted-models-gmm-slope
list(gmm2_1 = gmm2_1, gmm2_2 = gmm2_2, gmm2_3 = gmm2_3, gmm2_4 = gmm2_4)

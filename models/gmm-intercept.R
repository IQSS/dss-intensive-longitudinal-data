# Run from the project directory with the weekly intimacy data in data/.
library(lcmm)
time <- read.csv("data/weekly-intimacy.csv")

## ---- fit-gmm1-1
set.seed(2002)

gmm1_1 <- hlme(intimacy ~ 1 + time01, subject = "id",
               random = ~1, ng = 1, data = time, cor = "AR-time")

summary(gmm1_1)

## ---- fit-gmm1-2
gmm1_2 <- gridsearch(rep = 100, maxiter = 100, minit = gmm1_1,
                     m = hlme(intimacy ~ 1 + time01, subject = "id",
                              random = ~1, ng = 2, data = time,
                              mixture = ~ time01,
                              B = gmm1_1, cor = "AR-time", nwg = TRUE))
summary(gmm1_2)

## ---- fit-gmm1-3
gmm1_3 <- gridsearch(rep = 100, maxiter = 100, minit = gmm1_1,
                     m = hlme(intimacy ~ 1 + time01, subject = "id",
                              random = ~1, ng = 3, data = time,
                              mixture = ~ time01,
                              B = gmm1_1, cor = "AR-time", nwg = TRUE))

summary(gmm1_3)

## ---- fit-gmm1-4
gmm1_4 <- gridsearch(rep = 100, maxiter = 100, minit = gmm1_1,
                     m = hlme(intimacy ~ 1 + time01, subject = "id",
                              random = ~1, ng = 4, data = time,
                              mixture = ~ time01,
                              B = gmm1_1, cor = "AR-time", nwg = TRUE))

summary(gmm1_4)

## ---- fitted-models-gmm-intercept
list(gmm1_1 = gmm1_1, gmm1_2 = gmm1_2, gmm1_3 = gmm1_3, gmm1_4 = gmm1_4)

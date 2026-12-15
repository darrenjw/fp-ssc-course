{-# LANGUAGE OverloadedStrings #-}
module Lib
    ( readOptions
    , config
    , bernoulliLL
    ) where

import qualified DataFrame as D
import DataFrame.LinearModel

-- CSV parsing configuration.
readOptions :: D.ReadOptions
readOptions = D.defaultReadOptions
    { D.columnSeparator = ' '
    , D.headerSpec = D.ProvideNames
        [ "npreg", "glu", "bp", "skin"
        , "bmi", "ped", "age", "yy"
        ]
    }

-- Unregularized logistic regression configuration.
config :: LogisticConfig
config = defaultLogisticConfig
    { lgSolver = defaultSolverConfig
        { scL1Lambda = 0
        , scL2Lambda = 0
        , scMaxIter  = 10000
        , scTol      = 1.0e-5
        }
    }

-- Numerically stable softplus function.
softplus :: Double -> Double
softplus x = max 0 x + log (1 + exp (negate (abs x)))

-- Bernoulli log-likelihood for a single observation,
-- parameterized by the logit.
bernoulliLL :: Double -> Double -> Double
bernoulliLL y z =
    negate $ softplus ((1 - 2 * y) * z)

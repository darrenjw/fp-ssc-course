{-# LANGUAGE OverloadedStrings #-}
module Lib
    ( readOptions
    , config
    , classModel
    , coefficients
    , logLikelihood
    , require
    ) where

import qualified DataFrame as D
import qualified DataFrame.Metrics as Metrics
import DataFrame.LinearModel
import Data.Text (Text)
import qualified Data.Vector as V
import qualified Data.Vector.Unboxed as VU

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

classModel :: Eq a => a -> LogisticModel a -> Maybe LinearModel
classModel label model = do
    i <- V.elemIndex label (lgClasses model)
    lgModels model V.!? i

coefficients :: LinearModel -> [(Text, Double)]
coefficients model =
    zip
        (V.toList $ lmFeatureNames model)
        (VU.toList $ lmWeights model)

logLikelihood :: Metrics.Metric
logLikelihood logits observed =
    VU.sum $ VU.zipWith bernoulliLL observed logits

require :: String -> Maybe a -> IO a
require message = maybe (fail message) pure

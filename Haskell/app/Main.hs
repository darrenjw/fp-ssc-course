{-# LANGUAGE DataKinds #-}
{-# LANGUAGE FlexibleContexts #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeOperators #-}

module Main (main) where

import qualified DataFrame as D
import qualified DataFrame.Typed as DT
import qualified DataFrame.Metrics as Metrics

import DataFrame.LinearModel
import Data.Function ((&))
import DataFrame ((.=))

import qualified Data.Map.Strict as M
import Data.Maybe
import qualified Data.Vector as V
import qualified Data.Vector.Unboxed as VU

import Lib (readOptions, config, bernoulliLL)

-- Generate the typed dataframe schema.
$(DT.deriveSchemaFromCsvFileWith
    readOptions
    "Person"
    "../pima.data")

main :: IO ()
main = do
    putStrLn "Logistic regression"
    putStrLn "First load and process the data..."

    dat <- DT.readCsvWithOpts @Person readOptions "../pima.data"

    -- Convert integral covariates to Double.
    let df = dat
            & DT.applyMany @'["npreg", "glu", "bp", "skin", "age"]
                  (fromIntegral :: Int -> Double)

    print df

    -- Fit the logistic regression model.
    putStrLn "Now fit the logistic regression model..."

    let fitted = fit config (DT.col @"yy") df
        model  = fittedModel fitted

    print model

    -- Extract the model associated with the positive class.
    let i = fromJust (V.elemIndex "Yes" (lgClasses model))
        positive = lgModels model V.! i

    -- Print the fitted intercept.
    putStrLn "Intercept:"
    print $ lmIntercept positive

    -- Print the fitted regression coefficients.
    putStrLn "Coefficients:"
    mapM_ print $
        zip
            (V.toList $ lmFeatureNames positive)
            (VU.toList $ lmWeights positive)

    -- Extract the fitted model as composable expressions.
    let probability = logisticProbExprs model M.! "Yes"
        logit       = logisticMarginExprs model M.! "Yes"

    putStrLn "Probability expression:"
    putStrLn (D.prettyPrint probability)

    -- Derive the predicted class, probability and logit.
    let predicted = df
            & DT.derive @"prediction" (predict fitted)

        scored = DT.thaw predicted
            & D.deriveMany
              [ "probability" .= probability
              , "logit" .= logit
              ]

    putStrLn "Predictions:"
    print scored

    -- Encode the observed response for likelihood evaluation.
    let ys = map
                (\y -> if y == "Yes" then 1.0 else 0.0)
                (DT.columnAsList @"yy" df)

        zs = VU.toList $
                Metrics.columnOf (DT.thaw df) logit

        ll = sum $ zipWith bernoulliLL ys zs

    putStrLn "Log-likelihood:"
    print ll

    putStrLn "Goodbye."

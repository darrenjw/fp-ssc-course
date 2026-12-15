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

import qualified Data.Map.Strict as M

import Lib (readOptions
    , config
    , classModel
    , coefficients
    , logLikelihood
    , require)

$(DT.deriveSchemaFromCsvFileWith
    readOptions "Person" "../pima.data")

main :: IO ()
main = do
    df <- DT.readCsvWithOpts @Person readOptions "../pima.data"

    let training = df
            & DT.applyMany @'["npreg", "glu", "bp", "skin", "age"]
                (fromIntegral :: Int -> Double)

        target = DT.col @"yy"
        fitted = fit config target training
        model  = fittedModel fitted

    -- Select the positive class.
    positive <- require "Missing positive class" $
        classModel "Yes" model

    probability <- require "Missing probability expression" $
        M.lookup "Yes" (logisticProbExprs model)

    logit <- require "Missing logit expression" $
        M.lookup "Yes" (logisticMarginExprs model)

    -- Model inspection.
    print $ lmIntercept positive
    print $ coefficients positive
    putStrLn $ D.prettyPrint probability

    -- Predictions.
    let scored = training
               & DT.deriveMany
                   ( DT.as @"prediction"  (predict fitted)
                   . DT.as @"probability" (toTExpr probability)
                   . DT.as @"logit"       (toTExpr logit)
                   )

    print scored

    -- Evaluation.
    let observed = DT.ifThenElse
            (target DT..==. DT.lit "Yes")
            (DT.lit 1.0)
            (DT.lit 0.0)

    print $ Metrics.evaluate
        logLikelihood
        logit
        (DT.unTExpr observed)
        (DT.thaw training)

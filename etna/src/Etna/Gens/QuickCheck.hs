module Etna.Gens.QuickCheck where

import qualified Test.QuickCheck as QC

import Etna.Properties (DropFinalBlankArgs(..), UnintercalateArgs(..))

-- | Library-faithful generator: the bug is triggered whenever the
-- input reduces to @[]@ after @dropInitial@ (most simply when
-- @input == ""@). Drawing from a wider alphabet plus a sized length
-- means we routinely hit the empty-input case and many longer cases
-- that exercise the dropFinal recursion. The empty input is given
-- its own bucket so it surfaces every few hundred trials.
gen_drop_final_blank_empty_list :: QC.Gen DropFinalBlankArgs
gen_drop_final_blank_empty_list = QC.sized $ \sz -> do
  let cap = max 1 sz
  delimsLen <- QC.choose (1, max 1 (min 4 cap))
  delims <- QC.vectorOf delimsLen (QC.elements alphabet)
  inputLen <- QC.frequency
                [ (1, pure 0)
                , (9, QC.choose (0, max 0 (min 32 cap)))
                ]
  input <- QC.vectorOf inputLen (QC.elements alphabet)
  pure (DropFinalBlankArgs delims input)

-- | Library-faithful: the bug fires for any input ending in the
-- delimiter. A wider alphabet plus a sized length covers both short
-- single-char delimiters (which trigger most often when inputs end
-- in the delimiter) and longer inputs that exercise endBy's
-- trailing-chunk handling.
gen_unintercalate_is_inverse_of_intercalate :: QC.Gen UnintercalateArgs
gen_unintercalate_is_inverse_of_intercalate = QC.sized $ \sz -> do
  let cap = max 1 sz
  delimLen <- QC.choose (1, max 1 (min 4 cap))
  delim <- QC.vectorOf delimLen (QC.elements alphabet)
  inputLen <- QC.choose (0, max 0 (min 32 cap))
  input <- QC.vectorOf inputLen (QC.elements alphabet)
  pure (UnintercalateArgs delim input)

-- | Small alphabet of three characters. Two of them ("x", "y") are
-- candidate delimiters, one ("a") is non-delimiter. This mirrors the
-- upstream split test suite's small-alphabet style and keeps the
-- probability of a delimiter appearing (and inputs ending with one)
-- high enough to surface the bugs every few hundred trials.
alphabet :: [Char]
alphabet = "abxy"

module Etna.Gens.Falsify where

import           Data.List.NonEmpty (NonEmpty(..))
import qualified Test.Falsify.Generator as F
import qualified Test.Falsify.Range as FR

import Etna.Properties (DropFinalBlankArgs(..), UnintercalateArgs(..))

ne :: [a] -> NonEmpty a
ne []     = error "Etna.Gens.Falsify.ne: empty list"
ne (x:xs) = x :| xs

-- | Library-faithful: any input that reduces to @[]@ after
-- @dropInitial@ triggers the @last []@ crash. Falsify's
-- 'FR.between' is uniform over the closed interval, so widening to
-- 0..32 keeps the empty-input case present every ~33 trials while
-- exercising longer inputs through the recursion.
gen_drop_final_blank_empty_list :: F.Gen DropFinalBlankArgs
gen_drop_final_blank_empty_list = do
  let delimChars = ne alphabet
      inputChars = ne alphabet
  delims <- F.list (FR.between (1 :: Word, 4)) (F.elem delimChars)
  input  <- F.list (FR.between (0 :: Word, 32)) (F.elem inputChars)
  pure (DropFinalBlankArgs delims input)

-- | Library-faithful: any input ending in the delimiter exposes the
-- buggy @endBy@. With a 4-character alphabet (half delimiters), the
-- chance of a length-N input ending with one of two delimiter
-- characters is ~1/2 per trial, so the bug surfaces in the first
-- few dozen trials.
gen_unintercalate_is_inverse_of_intercalate :: F.Gen UnintercalateArgs
gen_unintercalate_is_inverse_of_intercalate = do
  let delimChars = ne alphabet
      inputChars = ne alphabet
  delim <- F.list (FR.between (1 :: Word, 4)) (F.elem delimChars)
  input <- F.list (FR.between (0 :: Word, 32)) (F.elem inputChars)
  pure (UnintercalateArgs delim input)

alphabet :: [Char]
alphabet = "abxy"

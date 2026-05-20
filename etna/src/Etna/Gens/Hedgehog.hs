module Etna.Gens.Hedgehog where

import           Hedgehog (Gen)
import qualified Hedgehog.Gen as Gen
import qualified Hedgehog.Range as Range

import Etna.Properties (DropFinalBlankArgs(..), UnintercalateArgs(..))

-- | Library-faithful: any input that reduces to @[]@ after
-- @dropInitial@ triggers the buggy @last []@ crash. Hedgehog's linear
-- range with shrink target 0 ensures the empty input is regularly
-- generated and shrinks land on it.
gen_drop_final_blank_empty_list :: Gen DropFinalBlankArgs
gen_drop_final_blank_empty_list = do
  delims <- Gen.string (Range.linear 1 4) (Gen.element alphabet)
  input  <- Gen.string (Range.linearFrom 0 0 32) (Gen.element alphabet)
  pure (DropFinalBlankArgs delims input)

-- | Library-faithful: any input ending in the delimiter exposes the
-- @endBy@ trailing-chunk loss. Linear-from-0 range plus a wider
-- length cap exercises both the short cases that hit the bug and
-- longer inputs that confirm the property holds for non-trailing
-- inputs as well.
gen_unintercalate_is_inverse_of_intercalate :: Gen UnintercalateArgs
gen_unintercalate_is_inverse_of_intercalate = do
  delim <- Gen.string (Range.linear 1 4) (Gen.element alphabet)
  input <- Gen.string (Range.linearFrom 0 0 32) (Gen.element alphabet)
  pure (UnintercalateArgs delim input)

-- | Small alphabet matching the upstream split test suite style.
alphabet :: [Char]
alphabet = "abxy"

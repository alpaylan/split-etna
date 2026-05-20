{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE MultiParamTypeClasses #-}

module Etna.Gens.SmallCheck where

import qualified Test.SmallCheck.Series as SC

import Etna.Properties (DropFinalBlankArgs(..), UnintercalateArgs(..))

-- | SmallCheck enumerates by depth. The empty-input crash for the
-- dropFinalBlank bug surfaces at depth 0 (input @""@). We expand the
-- alphabet from the original "ax" to "abxy" so the space at each
-- depth covers both delimiter and non-delimiter characters, and let
-- the length grow with depth up to 6 (depth 5 still fits a few
-- thousand cases).
series_drop_final_blank_empty_list :: Monad m => SC.Series m DropFinalBlankArgs
series_drop_final_blank_empty_list = do
  delimsLen <- SC.generate (\d -> [1 .. min (d + 1) 3])
  inputLen  <- SC.generate (\d -> [0 .. min d 6])
  delims <- replicateA delimsLen (SC.generate (\_ -> alphabet))
  input  <- replicateA inputLen  (SC.generate (\_ -> alphabet))
  pure (DropFinalBlankArgs delims input)
  where
    replicateA :: Applicative f => Int -> f a -> f [a]
    replicateA 0 _ = pure []
    replicateA k f = (:) <$> f <*> replicateA (k - 1) f

-- | Inputs ending in the delimiter trigger the @endBy@ inverse-failure.
-- The wider alphabet plus length range ensures inputs ending in a
-- delimiter character appear in the enumeration at every reachable
-- depth.
series_unintercalate_is_inverse_of_intercalate :: Monad m => SC.Series m UnintercalateArgs
series_unintercalate_is_inverse_of_intercalate = do
  delimLen <- SC.generate (\d -> [1 .. min (d + 1) 3])
  inputLen <- SC.generate (\d -> [0 .. min d 7])
  delim <- replicateA delimLen (SC.generate (\_ -> alphabet))
  input <- replicateA inputLen (SC.generate (\_ -> alphabet))
  pure (UnintercalateArgs delim input)
  where
    replicateA :: Applicative f => Int -> f a -> f [a]
    replicateA 0 _ = pure []
    replicateA k f = (:) <$> f <*> replicateA (k - 1) f

alphabet :: [Char]
alphabet = "abxy"

import Data.Set (Set)
import qualified Data.Set as Set
import Data.List (intercalate)

data Symbol = T String | NT String deriving (Eq, Ord)
type Production = (String, [Symbol])
type Grammar = [Production]

instance Show Symbol where
    show (T s)  = s
    show (NT s) = s

getProductive :: Grammar -> Set String
getProductive g = fixpoint step Set.empty
  where
    step prod = Set.fromList
        [ lhs | (lhs, rhs) <- g, all (isProductiveSym prod) rhs ]
    isProductiveSym _    (T _)    = True
    isProductiveSym prod (NT n)   = Set.member n prod
    fixpoint f x =
        let x' = f x
        in if x == x' then x else fixpoint f x'

getUnproductive :: Grammar -> Set String
getUnproductive g =
    Set.fromList (map fst g) `Set.difference` getProductive g

eliminateUnproductive :: Grammar -> Grammar
eliminateUnproductive g =
    [ (lhs, rhs)
    | (lhs, rhs) <- g
    , Set.member lhs prod
    , all (isOk prod) rhs
    ]
  where
    prod = getProductive g
    isOk _ (T _)  = True
    isOk p (NT n) = Set.member n p

showProduction :: Production -> String
showProduction (lhs, []) = lhs ++ " -> epsilon"
showProduction (lhs, rhs) = lhs ++ " -> " ++ unwords (map show rhs)

showGrammar :: Grammar -> String
showGrammar g = intercalate "; " (map showProduction g)

showStrSet :: Set String -> String
showStrSet s = "{" ++ intercalate ", " (Set.toAscList s) ++ "}"

runTest :: Int -> String -> Grammar -> Set String -> Set String -> IO ()
runTest n desc g expProd expUnprod = do
    let actualProd   = getProductive g
        actualUnprod = getUnproductive g
        simplified   = eliminateUnproductive g
    putStrLn $ "Test " ++ show n ++ ": " ++ desc
    putStrLn $ "  Grammar             : " ++ showGrammar g
    putStrLn $ "  Expected productive : " ++ showStrSet expProd
    putStrLn $ "  Actual productive   : " ++ showStrSet actualProd
    putStrLn $ "  Expected unproduct. : " ++ showStrSet expUnprod
    putStrLn $ "  Actual unproduct.   : " ++ showStrSet actualUnprod
    putStrLn $ "  Simplified grammar  : " ++ showGrammar simplified
    putStrLn $ if actualProd == expProd && actualUnprod == expUnprod
        then "  PASS\n" else "  FAIL\n"

main :: IO ()
main = do
    -- S -> A B
    -- A -> a
    -- B -> b
    let g1 = [ ("S", [NT "A", NT "B"])
             , ("A", [T "a"])
             , ("B", [T "b"])
             ]
    runTest 1 "all nonterminals productive" g1
        (Set.fromList ["S","A","B"]) Set.empty

    -- S -> A B | a
    -- A -> a
    -- B -> B C
    -- C -> B
    let g2 = [ ("S", [NT "A", NT "B"])
             , ("S", [T "a"])
             , ("A", [T "a"])
             , ("B", [NT "B", NT "C"])
             , ("C", [NT "B"])
             ]
    runTest 2 "B and C are unproductive (mutual recursion without base case)" g2
        (Set.fromList ["S","A"]) (Set.fromList ["B","C"])

    -- S -> A
    -- A -> B
    -- B -> C
    -- C -> c
    let g3 = [ ("S", [NT "A"])
             , ("A", [NT "B"])
             , ("B", [NT "C"])
             , ("C", [T "c"])
             ]
    runTest 3 "chain that becomes productive after several fixpoint rounds" g3
        (Set.fromList ["S","A","B","C"]) Set.empty

    -- S -> A | D
    -- A -> a
    -- D -> D D
    let g4 = [ ("S", [NT "A"])
             , ("S", [NT "D"])
             , ("A", [T "a"])
             , ("D", [NT "D", NT "D"])
             ]
    runTest 4 "isolated unproductive nonterminal D" g4
        (Set.fromList ["S","A"]) (Set.fromList ["D"])

import Data.List (intercalate, sort)
import qualified Data.Set as Set
import Data.Set (Set)

type State = String
type Transition = (State, String, State)

data Automaton = Automaton
    { states      :: [State]
    , initials    :: [State]
    , transitions :: [Transition]
    } deriving Show

reachableStates :: Automaton -> Set State
reachableStates fa = bfs Set.empty (initials fa)
  where
    bfs visited [] = visited
    bfs visited (x : xs)
        | Set.member x visited = bfs visited xs
        | otherwise =
            let neighbors = [ t | (s, _, t) <- transitions fa, s == x ]
            in bfs (Set.insert x visited) (neighbors ++ xs)

unreachableStates :: Automaton -> Set State
unreachableStates fa =
    Set.fromList (states fa) `Set.difference` reachableStates fa

showSet :: Set String -> String
showSet s = "[" ++ intercalate ", " (sort (Set.toList s)) ++ "]"

runTest :: Int -> String -> Automaton -> ([State], [State]) -> IO ()
runTest n desc fa (expReach, expUnreach) = do
    let actualReach   = reachableStates fa
        actualUnreach = unreachableStates fa
        expReachSet   = Set.fromList expReach
        expUnreachSet = Set.fromList expUnreach
    putStrLn $ "Test " ++ show n ++ ": " ++ desc
    putStrLn $ "  All states         : " ++ showSet (Set.fromList (states fa))
    putStrLn $ "  Expected reachable : " ++ showSet expReachSet
    putStrLn $ "  Actual reachable   : " ++ showSet actualReach
    putStrLn $ "  Expected unreach.  : " ++ showSet expUnreachSet
    putStrLn $ "  Actual unreach.    : " ++ showSet actualUnreach
    putStrLn $ if actualReach == expReachSet && actualUnreach == expUnreachSet
        then "  PASS\n" else "  FAIL\n"

main :: IO ()
main = do
    let fa1 = Automaton ["q0","q1","q2"] ["q0"]
                [("q0","a","q1"),("q1","b","q2")]
    runTest 1 "fully reachable automaton" fa1 (["q0","q1","q2"], [])

    let fa2 = Automaton ["q0","q1","q2"] ["q0"]
                [("q0","a","q1")]
    runTest 2 "one unreachable state" fa2 (["q0","q1"], ["q2"])

    let fa3 = Automaton ["q0","q1","q2","q3","q4"] ["q0"]
                [("q0","a","q1"),("q3","x","q4")]
    runTest 3 "several unreachable states" fa3 (["q0","q1"], ["q2","q3","q4"])

    let fa4 = Automaton ["q0","q1","q2","q3"] ["q0"]
                [("q0","a","q1"),("q1","b","q2"),("q2","c","q0"),("q2","d","q3")]
    runTest 4 "automaton with cycles" fa4 (["q0","q1","q2","q3"], [])

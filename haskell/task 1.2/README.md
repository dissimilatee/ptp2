## Парадигма функціонального програмування, мова Хаскель

### Розділ 1. Варіант 58

*Підрахувати кількість від'ємних чисел у списку та сформувати список з номерами позицій цих чисел.*

### Код програми
```haskell
import Data.List (intercalate)

negativePositions :: (Ord a, Num a) => [a] -> (Int, [Int])
negativePositions arr =
    let positions = [ i | (x, i) <- zip arr [1 ..], x < 0 ]
    in (length positions, positions)

parseInput :: Read a => String -> [a]
parseInput = map read . words

showArray :: Show a => [a] -> String
showArray arr = "[" ++ intercalate ", " (map show arr) ++ "]"

runTest :: (Ord a, Num a, Show a) => Int -> [a] -> (Int, [Int]) -> IO ()
runTest n input expected = do
    let result = negativePositions input
    putStrLn $ "Test " ++ show n ++ ":"
    putStrLn $ "  Input:    " ++ showArray input
    putStrLn $ "  Expected: count = " ++ show (fst expected) ++ ", positions = " ++ showArray (snd expected)
    putStrLn $ "  Result:   count = " ++ show (fst result) ++ ", positions = " ++ showArray (snd result)
    putStrLn $ if result == expected then "  PASS\n" else "  FAIL\n"

main :: IO ()
main = do
    putStrLn "Choose input type:"
    putStrLn "1 - Int"
    putStrLn "2 - Double"
    choice <- getLine

    putStrLn "Enter elements separated by spaces:"

    case choice of
        "1" -> do
            line <- getLine
            let input = parseInput line :: [Int]
                (cnt, positions) = negativePositions input
            putStrLn $ "Result: count = " ++ show cnt ++ ", positions = " ++ showArray positions

        "2" -> do
            line <- getLine
            let input = parseInput line :: [Double]
                (cnt, positions) = negativePositions input
            putStrLn $ "Result: count = " ++ show cnt ++ ", positions = " ++ showArray positions

        _ -> putStrLn "Invalid choice"

    putStrLn "\n"

    runTest 1 [3,-1,4,-1,5,-9,2] (3, [2,4,6] :: [Int])
    runTest 2 [1,2,3,4,5] (0, [] :: [Int])
    runTest 3 [-1,-2,-3] (3, [1,2,3] :: [Int])
    runTest 4 [-1.5, 2.0, -3.5, 0.0, -0.1] (3, [1,3,5] :: [Int])
```

### Результати тестів
![Tests](tests.jpg)

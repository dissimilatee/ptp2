## Парадигма функціонального програмування, мова Хаскель

### Розділ 1. Варіант 20

*Вилучити зі списку елементи, що входять у нього двічі.*

### Код програми
```haskell
import Data.List (intercalate)

count :: Eq a => a -> [a] -> Int
count x = length . filter (== x)

removeTwice :: Eq a => [a] -> [a]
removeTwice arr = filter (\x -> count x arr /= 2) arr

parseInput :: Read a => String -> [a]
parseInput = map read . words

showArray :: Show a => [a] -> String
showArray arr = "[" ++ intercalate ", " (map show arr) ++ "]"

runTest :: (Eq a, Show a) => Int -> [a] -> [a] -> IO ()
runTest n input expected = do
    let result = removeTwice input
    putStrLn $ "Test " ++ show n ++ ":"
    putStrLn $ "  Input:    " ++ showArray input
    putStrLn $ "  Expected: " ++ showArray expected
    putStrLn $ "  Result:   " ++ showArray result
    putStrLn $ if result == expected then "  PASS\n" else "  FAIL\n"

main :: IO ()
main = do
    putStrLn "Choose input type:"
    putStrLn "1 - Int"
    putStrLn "2 - Double"
    putStrLn "3 - String"
    choice <- getLine

    putStrLn "Enter elements separated by spaces:"

    case choice of
        "1" -> do
            line <- getLine
            let input = parseInput line :: [Int]
            putStrLn $ "Result: " ++ showArray (removeTwice input)

        "2" -> do
            line <- getLine
            let input = parseInput line :: [Double]
            putStrLn $ "Result: " ++ showArray (removeTwice input)

        "3" -> do
            line <- getLine
            let input = words line
            putStrLn $ "Result: " ++ showArray (removeTwice input)

        _ -> putStrLn "Invalid choice"

    putStrLn "\n"

    runTest 1 [1,2,3,2,4,5,1,1] ([1,3,4,5,1,1] :: [Int])
    runTest 2 ["a","b","a","c","b"] ["c"]
    runTest 3 [1.1,2.2,1.1,3.3] ([2.2,3.3] :: [Double])
    runTest 4 [5,5,5,6,6,7] ([5,5,5,7] :: [Int])
```

### Результати тестів
![Tests](tests.jpg)

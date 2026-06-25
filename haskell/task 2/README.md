## Парадигма функціонального програмування, мова Хаскель

### Розділ 2. Варіант 28

*Розбити заданий список на кілька списків, записуючи у перший список значення, які менші за 11, у другий – які менші за 22 та не потрапили до попереднього списку, у третій – які менші за 33 та не потрапили до двох попередніх списків, у четвертий – які менші за 44 та не потрапили до попередніх списків і т.д.*

### Код програми
```haskell
import Data.List (intercalate, groupBy, sortOn)
import Data.Function (on)

bucketIndex :: (Ord a, Num a) => a -> Int
bucketIndex x = go 0
  where
    go k
        | x < 11 * fromIntegral (k + 1) = k
        | otherwise                     = go (k + 1)

splitByElevens :: (Ord a, Num a) => [a] -> [[a]]
splitByElevens xs =
    map (map snd) $
    groupBy ((==) `on` fst) $
    sortOn fst [(bucketIndex x, x) | x <- xs]

showArray :: Show a => [a] -> String
showArray arr = "[" ++ intercalate ", " (map show arr) ++ "]"

show2DArray :: Show a => [[a]] -> String
show2DArray arr = "[" ++ intercalate ", " (map showArray arr) ++ "]"

runTest :: (Ord a, Num a, Show a) => Int -> [a] -> [[a]] -> IO ()
runTest n input expected = do
    let result = splitByElevens input
    putStrLn $ "Test " ++ show n ++ ":"
    putStrLn $ "  Input:    " ++ showArray input
    putStrLn $ "  Expected: " ++ show2DArray expected
    putStrLn $ "  Result:   " ++ show2DArray result
    putStrLn $ if result == expected then "  PASS\n" else "  FAIL\n"

main :: IO ()
main = do
    runTest 1 [5, 15, 25, 35, 3]
        [[5,3], [15], [25], [35]]

    runTest 2 [40, 12, 1, 23]
        [[1], [12], [23], [40]]

    runTest 3 [-4, 0, 10, 21, 33]
        [[-4,0,10], [21], [33]]

    runTest 4 [11, 22, 33, 44]
        [[11], [22], [33], [44]]
```

### Результати тестів
![Tests](tests.jpg)

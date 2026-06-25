## Парадигма функціонального програмування, мова Хаскель

### Розділ 5. Варіант (2, 6, 3)

*Створити та протестувати набір Maybe-функцій для безпечного обчислення заданих математичних виразів і їхніх суперпозицій із використанням монадних операцій та do-нотації.*

Номер у списку з двох академічних груп: n = 3. Трійка (k,l,m), отримана за останніми трьома цифрами добутку 421 * 3 = 1263, дорівнює (2,6,3), тому використовуються вирази f2, f6, f3:

- f2(x) = 1 / (n·x + lg(x))
- f6(x) = 1 / (x² - n·x + 1)
- f3(x) = 1 / (lg(x) + sqrt(n))

### Код програми
```haskell
module Main where
import Text.Printf (printf)

nConst :: Double
nConst = 3.0

safeLog10 :: Double -> Maybe Double
safeLog10 x
    | x > 0     = Just (logBase 10 x)
    | otherwise = Nothing

safeSqrt :: Double -> Maybe Double
safeSqrt x
    | x >= 0    = Just (sqrt x)
    | otherwise = Nothing

safeReciprocal :: Double -> Maybe Double
safeReciprocal x
    | abs x < 1e-12 = Nothing
    | otherwise     = Just (1 / x)

-- u1(x) = f2(x) = 1 / (n*x + lg(x))
u1 :: Double -> Maybe Double
u1 x = do
    logX <- safeLog10 x
    safeReciprocal (nConst * x + logX)

-- u2(x) = f6(x) = 1 / (x^2 - n*x + 1)
u2 :: Double -> Maybe Double
u2 x = safeReciprocal (x * x - nConst * x + 1)

-- u3(x) = f3(x) = 1 / (lg(x) + sqrt(n))
u3 :: Double -> Maybe Double
u3 x = do
    logX <- safeLog10 x
    sqN  <- safeSqrt nConst
    safeReciprocal (logX + sqN)

-- u1(u2(u3(x)))
superpositionDo :: Double -> Maybe Double
superpositionDo x = do
    res3 <- u3 x
    res2 <- u2 res3
    u1 res2

superpositionBind :: Double -> Maybe Double
superpositionBind x = u3 x >>= u2 >>= u1

-- binaryFunction(x, n) = f3 generalised: 1 / (lg(x) + sqrt(n))
binaryFunction :: Double -> Double -> Maybe Double
binaryFunction x n = do
    logX <- safeLog10 x
    sqN  <- safeSqrt n
    safeReciprocal (logX + sqN)

-- v(u1(x), u2(x))
binarySuperpositionDo :: Double -> Maybe Double
binarySuperpositionDo x = do
    res1 <- u1 x
    res2 <- u2 x
    binaryFunction res1 res2

binarySuperpositionBind :: Double -> Maybe Double
binarySuperpositionBind x =
    u1 x >>= \res1 ->
    u2 x >>= \res2 ->
    binaryFunction res1 res2

testUnary :: String -> (Double -> Maybe Double) -> Double -> IO ()
testUnary name f x = case f x of
    Just val -> printf "  %s(%.2f) = Just %.4f\n" name x val
    Nothing  -> printf "  %s(%.2f) = Nothing (Domain Error)\n" name x

main :: IO ()
main = do
    putStrLn "1. Testing Unary Functions"

    putStrLn "Testing u1(x) = 1 / (3x + lg(x)) | Domain: x > 0, 3x + lg(x) /= 0"
    testUnary "u1" u1 1.0
    testUnary "u1" u1 0.1
    testUnary "u1" u1 0.0

    putStrLn "\nTesting u2(x) = 1 / (x^2 - 3x + 1) | Domain: x^2 - 3x + 1 /= 0"
    testUnary "u2" u2 1.0
    testUnary "u2" u2 0.0
    let goldenRoot = (3 - sqrt 5) / 2
    testUnary "u2" u2 goldenRoot

    putStrLn "\nTesting u3(x) = 1 / (lg(x) + sqrt(3)) | Domain: x > 0"
    testUnary "u3" u3 1.0
    testUnary "u3" u3 10.0
    testUnary "u3" u3 0.0
    testUnary "u3" u3 (-1.0)

    putStrLn "\n2. Testing Unary Superposition: u1(u2(u3(x)))"

    putStrLn "Using Do-notation:"
    testUnary "superpositionDo" superpositionDo 10.0
    testUnary "superpositionDo" superpositionDo 1.0

    putStrLn "\nUsing Bind (>>=):"
    testUnary "superpositionBind" superpositionBind 10.0
    testUnary "superpositionBind" superpositionBind 1.0

    putStrLn "\n3. Testing Binary Function: v(x, n) = 1 / (lg(x) + sqrt(n))"

    let testBin x n = case binaryFunction x n of
            Just val -> printf "  v(%.2f, %.2f) = Just %.4f\n" x n val
            Nothing  -> printf "  v(%.2f, %.2f) = Nothing (Domain Error)\n" x n

    testBin 1.0 4.0
    testBin (-1.0) 4.0
    testBin 1.0 (-4.0)

    putStrLn "\n4. Testing Binary Superposition: v(u1(x), u2(x))"

    putStrLn "Using Do-notation:"
    testUnary "binarySuperDo" binarySuperpositionDo 3.0
    testUnary "binarySuperDo" binarySuperpositionDo 0.5

    putStrLn "\nUsing Bind (>>=):"
    testUnary "binarySuperBind" binarySuperpositionBind 3.0
    testUnary "binarySuperBind" binarySuperpositionBind 0.5
```

### Результати тестів
![Tests](tests.jpg)

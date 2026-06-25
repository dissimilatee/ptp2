## Парадигма функціонального програмування, мова Хаскель

### Розділ 4. Варіант (обраний, узгоджується з викладачем). (8 + 3 = 11 балів)

*Виявити продуктивні та непродуктивні нетермінали. Забезпечити еквівалентне перетворення граматики з метою елімінації непродуктивних нетерміналів.*

### Код програми
```haskell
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
```

### Опис алгоритму

Нетермінал $A$ контекстно-вільної граматики $G = (V, \Sigma, R, S)$ є **продуктивним**, якщо з нього можна вивести хоча б один термінальний рядок: $A \Rightarrow^* w$, $w \in \Sigma^*$. Якщо такого рядка не існує — нетермінал **непродуктивний**.

Множина продуктивних нетерміналів обчислюється методом найменшої нерухомої точки (least fixed point):
1. На кожному кроці перевіряється кожне правило $A \to \alpha$ граматики: якщо всі символи $\alpha$ є або термінальними, або нетерміналами, що вже визнані продуктивними на попередньому кроці, то $A$ додається до множини продуктивних.
2. Процес повторюється, доки множина продуктивних нетерміналів не перестане змінюватися (`fixpoint`).

Непродуктивні нетермінали обчислюються як різниця множини всіх нетерміналів граматики та множини продуктивних (`getUnproductive`).

Для еквівалентного перетворення граматики (`eliminateUnproductive`) залишаються лише ті правила, у яких ліва частина — продуктивний нетермінал, а права частина складається виключно з терміналів та продуктивних нетерміналів. Інакше кажучи, видаляються як самі непродуктивні нетермінали, так і всі правила, що на них посилаються.

### Обґрунтування завершуваності

Множина нетерміналів $V$ граматики є скінченною, $|V| = n$. Функція `step`, що обчислює черговий наближення продуктивних нетерміналів, є **монотонною**: якщо `prod ⊆ prod'`, то `step prod ⊆ step prod'`, тобто множина продуктивних нетерміналів на кожному кроці може лише зростати (`prod ⊆ step prod`), оскільки раніше визнані продуктивними нетермінали залишаються продуктивними і надалі.

Оскільки множина $V$ скінченна, а послідовність наближень `Set.empty, step Set.empty, step (step Set.empty), ...` є монотонно зростаючою послідовністю підмножин $V$, вона не може зростати нескінченно: щонайбільше через $|V|$ кроків (коли на кожному кроці додається хоча б один новий елемент) або раніше досягається нерухома точка, коли $x = step(x)$, і рекурсія `fixpoint` завершується.

### Опис ітеративного процесу

#### Ініціалізація (нульовий крок)
Початкове наближення множини продуктивних нетерміналів — порожня множина: `Set.empty`.

#### Загальний крок ітерації
Обчислюється нове наближення `step prod`: для кожного правила $(lhs, rhs)$ граматики перевіряється, чи всі символи `rhs` є термінальними, або нетерміналами, присутніми у поточному наближенні `prod`. Якщо так, `lhs` входить до нового наближення.

#### Умова припинення ітерації
Ітерація `fixpoint` зупиняється, коли чергове наближення `x'` дорівнює попередньому `x` (`x == x'`) — це означає, що жодних нових продуктивних нетерміналів додати неможливо, і досягнуто найменшої нерухомої точки.

#### Оцінка максимальної кількості кроків
Нехай $|V|$ — кількість нетерміналів, $|P|$ — кількість правил граматики, $L$ — максимальна довжина правої частини правила. Оскільки множина продуктивних нетерміналів монотонно зростає і обмежена $|V|$, кількість ітерацій `fixpoint`, на яких відбувається реальна зміна множини, не перевищує $|V|$ (плюс одна завершальна ітерація без змін). Кожна ітерація переглядає всі $|P|$ правил, а перевірка одного правила вимагає $\mathcal{O}(L)$ операцій. Тому загальна оцінка складності становить $\mathcal{O}(|V| \cdot |P| \cdot L)$.

### Результати тестів
![Tests](tests.jpg)

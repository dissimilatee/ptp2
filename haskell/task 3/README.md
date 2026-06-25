## Парадигма функціонального програмування, мова Хаскель

### Розділ 3. Варіант (обраний, узгоджується з викладачем). (8 + 3 = 11 балів)

*Виявити досяжні та недосяжні стани скінченого автомату.*

### Код програми
```haskell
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
```

### Опис алгоритму

Потрібно визначити множину досяжних та недосяжних станів скінченного автомата $M = (Q, \Sigma, \delta, q_0, F)$.

Стани автомата розглядаються як вершини орієнтованого графа, а переходи $\delta$ — як ребра цього графа. Алгоритм виконує обхід графа в ширину (BFS), починаючи з множини початкових станів `initials`:
1. Множина досяжних станів `reachableStates` накопичується під час обходу: на кожному кроці з фронту черги вилучається стан `x`; якщо він ще не відвіданий, він додається до множини відвіданих `visited`, а всі стани, в які існує перехід з `x`, додаються у кінець черги обходу.
2. Множина недосяжних станів `unreachableStates` обчислюється як різниця множини всіх станів автомата `states` та множини досяжних станів (`Set.difference`).

### Обґрунтування завершуваності

Множина станів автомата $Q$ є скінченною ($|Q| = n$). Функція `bfs` рекурсивно обробляє черга станів, причому:
- кожен стан потрапляє до множини `visited` не більше одного разу (завдяки перевірці `Set.member x visited`);
- оскільки `visited` може лише зростати і обмежена зверху множиною $Q$, після щонайбільше $n$ успішних додавань до `visited` подальші стани, що зустрічаються в черзі, будуть або вже відвіданими (і одразу відкидаються), або черга стане порожньою.

Отже, рекурсія `bfs` гарантовано завершується, оскільки множина `visited` є монотонно зростаючою скінченною множиною, обмеженою $|Q|$, і кожен виклик або збільшує `visited`, або зменшує залишок черги без зміни `visited`.

### Опис ітеративного процесу

#### Ініціалізація (нульовий крок)
Початковий стан обчислення: `visited = Set.empty`, черга обходу — список початкових станів автомата `initials fa`.

#### Загальний крок ітерації
З голови черги вилучається стан `x`:
- якщо `x` вже міститься у `visited`, він просто відкидається, і обробка переходить до решти черги `xs`;
- якщо `x` ще не відвіданий, він додається до `visited`, а до кінця черги дописуються всі стани `t`, для яких існує перехід `(x, _, t)` у списку `transitions fa`.

#### Умова припинення ітерації
Рекурсія `bfs` завершується, коли черга обходу стає порожнім списком `[]` — у цей момент повертається накопичена множина `visited`, яка і є множиною досяжних станів.

#### Оцінка максимальної кількості кроків
Нехай $|Q|$ — кількість станів, а $|E|$ — кількість переходів автомата. Кожен стан додається до `visited` щонайбільше один раз, тому виконується щонайбільше $|Q|$ "продуктивних" кроків (з розширенням черги). Кожне ребро графа переходів переглядається щонайбільше один раз — під час розкриття сусідів стану, з якого воно виходить. Тому загальна кількість кроків алгоритму обмежена $\mathcal{O}(|Q| + |E|)$.

### Результати тестів
![Tests](tests.jpg)

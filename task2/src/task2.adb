with Ada.Text_IO; use Ada.Text_IO;

procedure Task2 is

   -- Захищений об'єкт для бінарного семафора (Виделка)
   protected type Binary_Semaphore is
      entry Wait;
      procedure Signal;
   private
      Available : Boolean := True;
   end Binary_Semaphore;

   protected body Binary_Semaphore is
      entry Wait when Available is
      begin
         Available := False;
      end Wait;

      procedure Signal is
      begin
         Available := True;
      end Signal;
   end Binary_Semaphore;

   -- Захищений об'єкт для лічильного семафора (Офіціант)
   -- Приймає початкову кількість дозволів під час ініціалізації
   protected type Counting_Semaphore (Initial_Count : Natural) is
      entry Wait;
      procedure Signal;
   private
      Count : Natural := Initial_Count;
   end Counting_Semaphore;

   protected body Counting_Semaphore is
      entry Wait when Count > 0 is
      begin
         Count := Count - 1;
      end Wait;

      procedure Signal is
      begin
         Count := Count + 1;
      end Signal;
   end Counting_Semaphore;

   -- Масив виделок
   Forks : array (0 .. 4) of Binary_Semaphore;

   -- Офіціант: дозволяємо одночасно їсти лише двом (Варіант 1)
   -- Щоб використати Варіант 2, змініть (2) на (4)
   Waiter : Counting_Semaphore (2);

   -- Оголошення типу задачі Філософа
   task type Philosopher_Task (Id : Integer);

   -- Тіло задачі Філософа
   task body Philosopher_Task is
      Left_Fork  : constant Integer := (Id + 1) mod 5;
      Right_Fork : constant Integer := Id;
   begin
      for I in 1 .. 10 loop
         Put_Line ("Philosopher " & Integer'Image (Id) & " is thinking " & Integer'Image (I) & " times");

         -- Просимо дозвіл у офіціанта
         Waiter.Wait;

         -- Отримавши дозвіл, безпечно беремо виделки
         Forks (Right_Fork).Wait;
         Forks (Left_Fork).Wait;

         Put_Line ("Philosopher " & Integer'Image (Id) & " is eating " & Integer'Image (I) & " times");

         -- Кладемо виделки назад
         Forks (Left_Fork).Signal;
         Forks (Right_Fork).Signal;

         -- Повертаємо дозвіл офіціанту
         Waiter.Signal;
      end loop;
   end Philosopher_Task;

   -- Створення 5 задач (філософів)
   P0 : Philosopher_Task (0);
   P1 : Philosopher_Task (1);
   P2 : Philosopher_Task (2);
   P3 : Philosopher_Task (3);
   P4 : Philosopher_Task (4);

begin
   -- Головна процедура чекає завершення всіх задач
   null;
end Task2;

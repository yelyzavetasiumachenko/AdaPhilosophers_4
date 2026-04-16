with Ada.Text_IO; use Ada.Text_IO;

procedure Task1 is

   -- Реалізація бінарного семафора через захищений об'єкт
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

   -- Масив виделок (семафорів)
   Forks : array (0 .. 4) of Binary_Semaphore;

   -- Оголошення типу задачі Філософа
   task type Philosopher_Task (Id : Integer);

   -- Тіло задачі Філософа
   task body Philosopher_Task is
      Left_Fork   : constant Integer := (Id + 1) mod 5;
      Right_Fork  : constant Integer := Id;
      First_Fork  : Integer;
      Second_Fork : Integer;
   begin
      -- Асиметричний філософ
      if Id = 4 then
         First_Fork  := Left_Fork;
         Second_Fork := Right_Fork;
      else
         First_Fork  := Right_Fork;
         Second_Fork := Left_Fork;
      end if;

      for I in 1 .. 10 loop
         -- Вивід на екран (використовуємо 'Image для перетворення чисел у текст)
         Put_Line ("Philosopher " & Integer'Image (Id) & " is thinking " & Integer'Image (I) & " times");

         Forks (First_Fork).Wait;
         Forks (Second_Fork).Wait;

         Put_Line ("Philosopher " & Integer'Image (Id) & " is eating " & Integer'Image (I) & " times");

         Forks (Second_Fork).Signal;
         Forks (First_Fork).Signal;
      end loop;
   end Philosopher_Task;

   -- Створення 5 задач (філософів), які запускаються автоматично
   P0 : Philosopher_Task (0);
   P1 : Philosopher_Task (1);
   P2 : Philosopher_Task (2);
   P3 : Philosopher_Task (3);
   P4 : Philosopher_Task (4);

begin
   -- Головна процедура просто чекає, поки всі задачі завершать своє виконання
   null;
end Task1;
with Ada.Text_IO; use Ada.Text_IO;

procedure Task4 is

   type State_Type is (Thinking, Hungry, Eating);

   -- Захищений об'єкт, який виступає глобальним монітором
   protected Table is
      -- Процедура для оголошення голоду
      procedure Declare_Hungry (Id : Integer);
      
      -- Сімейство точок входу (entry family). 
      -- Потік буде чекати тут, поки умова не стане істинною.
      entry Wait_To_Eat (0 .. 4);
      
      -- Процедура повернення виделок
      procedure Put_Forks (Id : Integer);
   private
      States : array (0 .. 4) of State_Type := (others => Thinking);
      
      -- Масив прапорців, які дозволяють або забороняють вхід у Wait_To_Eat
      Can_Eat : array (0 .. 4) of Boolean := (others => False);
      
      -- Внутрішня процедура для оновлення дозволів усіх філософів
      procedure Update_Can_Eat;
   end Table;

   protected body Table is
      
      -- Перевіряємо стани всіх філософів і оновлюємо прапорці дозволу
      procedure Update_Can_Eat is
      begin
         for I in 0 .. 4 loop
            Can_Eat (I) := 
               States (I) = Hungry and then 
               States ((I + 4) mod 5) /= Eating and then 
               States ((I + 1) mod 5) /= Eating;
         end loop;
      end Update_Can_Eat;

      procedure Declare_Hungry (Id : Integer) is
      begin
         States (Id) := Hungry;
         Update_Can_Eat;
      end Declare_Hungry;

      -- Бар'єр: потік пройде сюди ТІЛЬКИ якщо Can_Eat(Id) = True
      entry Wait_To_Eat (for Id in 0 .. 4) when Can_Eat (Id) is
      begin
         States (Id) := Eating;
         Update_Can_Eat;
      end Wait_To_Eat;

      procedure Put_Forks (Id : Integer) is
      begin
         States (Id) := Thinking;
         Update_Can_Eat; -- Оновлення розблокує очікуючих сусідів
      end Put_Forks;
      
   end Table;

   -- Оголошення типу задачі Філософа
   task type Philosopher_Task (Id : Integer);

   task body Philosopher_Task is
   begin
      for I in 1 .. 10 loop
         Put_Line ("Philosopher " & Integer'Image (Id) & " is thinking " & Integer'Image (I) & " times");
         
         -- Аналог table.takeForks(id)
         Table.Declare_Hungry (Id);
         Table.Wait_To_Eat (Id);
         
         Put_Line ("Philosopher " & Integer'Image (Id) & " is eating " & Integer'Image (I) & " times");
         
         -- Аналог table.putForks(id)
         Table.Put_Forks (Id);
      end loop;
   end Philosopher_Task;

   -- Створення 5 задач (філософів)
   P0 : Philosopher_Task (0);
   P1 : Philosopher_Task (1);
   P2 : Philosopher_Task (2);
   P3 : Philosopher_Task (3);
   P4 : Philosopher_Task (4);

begin
   -- Головна програма чекає завершення всіх задач
   null;
end Task4;

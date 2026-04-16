with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;

procedure Task3 is

   -- Захищений об'єкт, що імітує TryLock
   protected type Fork_Type is
      procedure Try_Acquire (Success : out Boolean);
      procedure Release;
   private
      Available : Boolean := True;
   end Fork_Type;

   protected body Fork_Type is
      -- Звичайна процедура не блокує потік, на відміну від entry
      procedure Try_Acquire (Success : out Boolean) is
      begin
         if Available then
            Available := False;
            Success := True;
         else
            Success := False;
         end if;
      end Try_Acquire;

      procedure Release is
      begin
         Available := True;
      end Release;
   end Fork_Type;

   -- Масив виделок
   Forks : array (0 .. 4) of Fork_Type;

   -- Оголошення типу задачі Філософа
   task type Philosopher_Task (Id : Integer);

   task body Philosopher_Task is
      Left_Fork     : constant Integer := (Id + 1) mod 5;
      Right_Fork    : constant Integer := Id;
      Left_Success  : Boolean;
      Right_Success : Boolean;
      Eating        : Boolean;
      Rand_Sleep    : Float;
      Gen           : Generator; -- Генератор випадкових чисел для цього потоку
   begin
      Reset (Gen); -- Ініціалізація генератора

      for I in 1 .. 10 loop
         Put_Line ("Philosopher " & Integer'Image (Id) & " is thinking " & Integer'Image (I) & " times");
         
         Eating := False;
         
         while not Eating loop
            Left_Success  := False;
            Right_Success := False;
            
            -- Намагаємося взяти ліву виделку
            Forks (Left_Fork).Try_Acquire (Left_Success);
            
            if Left_Success then
               -- Намагаємося взяти праву виделку
               Forks (Right_Fork).Try_Acquire (Right_Success);
               
               if Right_Success then
                  Put_Line ("Philosopher " & Integer'Image (Id) & " is eating " & Integer'Image (I) & " times");
                  
                  -- Повертаємо виделки на стіл
                  Forks (Right_Fork).Release;
                  Forks (Left_Fork).Release;
                  Eating := True;
               else
                  -- Якщо праву взяти не вдалося, обов'язково кладемо ліву назад
                  Forks (Left_Fork).Release;
               end if;
            end if;
            
            -- Якщо взяти виделки не вдалося, відпочиваємо (від 0 до 10 мс)
            if not Eating then
               Rand_Sleep := Random (Gen) * 0.01; -- 0.01 секунди = 10 мілісекунд
               delay Duration (Rand_Sleep);
            end if;
         end loop;
      end loop;
   end Philosopher_Task;

   -- Створення 5 задач (філософів)
   P0 : Philosopher_Task (0);
   P1 : Philosopher_Task (1);
   P2 : Philosopher_Task (2);
   P3 : Philosopher_Task (3);
   P4 : Philosopher_Task (4);

begin
   -- Головна програма чекає
   null;
end Task3;
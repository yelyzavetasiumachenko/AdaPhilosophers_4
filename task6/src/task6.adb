with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;

procedure Task6 is

   -- Захищений об'єкт для виделки з підтримкою блокування
   protected type Fork_Type is
      entry Acquire;
      procedure Release;
   private
      Available : Boolean := True;
   end Fork_Type;

   protected body Fork_Type is
      entry Acquire when Available is
      begin
         Available := False;
      end Acquire;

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
      Left_Fork  : constant Integer := (Id + 1) mod 5;
      Right_Fork : constant Integer := Id;
      Eating     : Boolean;
      Rand_Sleep : Float;
      Gen        : Generator;
   begin
      Reset (Gen);

      for I in 1 .. 10 loop
         Put_Line ("Philosopher " & Integer'Image (Id) & " is thinking " & Integer'Image (I) & " times");
         
         Eating := False;
         
         while not Eating loop
            
            -- Спроба взяти ліву виделку з таймаутом 50 мс
            select
               Forks (Left_Fork).Acquire;
               
               -- Якщо вдалося взяти ліву, пробуємо взяти праву з таймаутом 50 мс
               select
                  Forks (Right_Fork).Acquire;
                  
                  -- Обидві виделки отримано
                  Put_Line ("Philosopher " & Integer'Image (Id) & " is eating " & Integer'Image (I) & " times");
                  
                  delay 0.01; -- Імітація їжі (10 мс)
                  
                  Forks (Right_Fork).Release;
                  Forks (Left_Fork).Release;
                  Eating := True;
                  
               or
                  delay 0.05; -- Таймаут для другої виделки (50 мс)
                  -- Час вийшов, праву не отримали -> кладемо ліву назад
                  Forks (Left_Fork).Release;
               end select;
               
            or
               delay 0.05; -- Таймаут для першої виделки (50 мс)
            end select;
            
            -- Якщо не вдалося поїсти, робимо випадкову затримку для уникнення livelock
            if not Eating then
               Rand_Sleep := Random (Gen) * 0.02; -- Відпочиваємо до 20 мс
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
   -- Головна програма чекає завершення задач
   null;
end Task6;
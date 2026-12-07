package com.mxw.data.quest
{
   public final class QuestActionType
   {
      
      public static const START_QUEST:int = 1;
      
      public static const COMPLETE_QUEST:int = 2;
      
      public static const FORFEIT_QUEST:int = 3;
      
      public static const SCRIPT_START_QUEST:int = 4;
      
      public static const SCRIPT_END_QUEST:int = 5;
      
      public static const FLAG_QUEST:int = 6;
      
      public static const UNFLAG_QUEST:int = 7;
      
      public static const DECREASE_QUEST_REQ_LEVEL:int = 8;
      
      public static const INCREASE_QUEST_ACT_LEVEL:int = 9;
      
      public static const COMPLETE_QUEST_LOOP:int = 10;
      
      public function QuestActionType()
      {
         super();
      }
   }
}


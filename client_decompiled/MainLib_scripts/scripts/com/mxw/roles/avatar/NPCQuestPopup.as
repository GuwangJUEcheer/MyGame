package com.mxw.roles.avatar
{
   import com.mxw.common.gameCommon.TickMovie;
   import com.mxw.data.enums.NpcQuestStatus;
   
   public class NPCQuestPopup
   {
      
      public function NPCQuestPopup()
      {
         super();
      }
      
      public static function getQuestIcon(param1:int) : TickMovie
      {
         var _loc2_:TickMovie = null;
         switch(param1)
         {
            case NpcQuestStatus.QUEST_CAN_START:
               _loc2_ = new TickMovie();
               _loc2_.motion = "QuestIcon_0";
               break;
            case NpcQuestStatus.QUEST_IN_PROGRESS:
               _loc2_ = new TickMovie();
               _loc2_.motion = "QuestIcon_1";
               break;
            case NpcQuestStatus.QUEST_CAN_COMPLETE:
               _loc2_ = new TickMovie();
               _loc2_.motion = "QuestIcon_2";
               break;
            default:
               _loc2_ = null;
         }
         return _loc2_;
      }
   }
}


package com.mxw.roles.controllers
{
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.roles.NPC;
   import com.mxw.roles.avatar.NPCSprite;
   
   public class NpcController extends AbstractController
   {
      
      private var _walkLeftTime:int = 0;
      
      private var _actionNullLastTick:Boolean = true;
      
      public function NpcController()
      {
         super();
      }
      
      private function get npc() : NPCSprite
      {
         return (target as NPC).npcSprite;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Boolean = false;
         if(this.npc.allActions != null && this._actionNullLastTick)
         {
            this._actionNullLastTick = false;
            this.npc.npcAction = this.npc.allActions[Math.floor(this.npc.allActions.length * Math.random())];
         }
         if(this._walkLeftTime <= 0)
         {
            this._walkLeftTime = MathAD.rnd(30000,60000);
            if(this.npc.allActions != null)
            {
               this._actionNullLastTick = false;
               this.npc.npcAction = this.npc.allActions[Math.floor(this.npc.allActions.length * Math.random())];
            }
            else
            {
               this._actionNullLastTick = true;
            }
            _loc2_ = Math.random() * 100 > 50;
            if(Boolean(this.npc.speak) && Boolean(this.npc.speak.length > 0) && _loc2_)
            {
               this.npc.speakWords(this.npc.speak[Math.floor(this.npc.speak.length * Math.random())]);
            }
            else
            {
               this.npc.endSpeakWords();
            }
         }
         else
         {
            this._walkLeftTime -= param1;
         }
      }
   }
}


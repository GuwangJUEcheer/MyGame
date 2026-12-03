package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.game.ui.UI;
   import com.mxw.roles.Character;
   import com.mxw.roles.mobAttack.SkillDataTool;
   
   public class MuVsXiaoHandler
   {
      
      private static var _instance:*;
      
      public var skillId:int = Job0.MuVsXiaoBuff;
      
      public function MuVsXiaoHandler()
      {
         super();
      }
      
      public static function getInstance() : MuVsXiaoHandler
      {
         if(!_instance)
         {
            _instance = new MuVsXiaoHandler();
         }
         return _instance;
      }
      
      public function setJinshuEffect(param1:int, param2:int, param3:Boolean) : void
      {
         var _loc4_:Character = CharacterHandler.getInstance().getCharacter(param1);
         if(_loc4_)
         {
            _loc4_.setBellNumber(param2);
            if(param3)
            {
               if(param2 >= 10)
               {
                  _loc4_.addBellAura("Effect_BellGuanHuan");
               }
            }
            else
            {
               _loc4_.destroyBellAura();
            }
         }
      }
      
      public function updateJinShuBuff(param1:int) : void
      {
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:* = undefined;
         var _loc6_:Object = null;
         var _loc7_:* = undefined;
         UI.getInstance().content.buffPanel.removeBuff(this.skillId);
         API.player.setBellNumber(param1);
         if(param1 != 0)
         {
            _loc4_ = " ";
            _loc2_ = StringTool.getSkillString(this.skillId,"desc");
            _loc5_ = SkillDataTool.getSkillData(this.skillId);
            if(_loc5_)
            {
               _loc5_ = _loc5_["params"];
               _loc2_ = _loc2_.replace("{count}",param1);
               for(_loc7_ in _loc5_)
               {
                  _loc2_ = _loc2_.replace("{" + _loc7_ + "}",Math.min(parseInt(_loc5_[_loc7_]) * param1,100));
               }
            }
            _loc3_ = PicTool.getSkillPic(this.skillId);
            _loc6_ = {
               "skillId":this.skillId,
               "name":_loc4_,
               "remainTime":2100000001,
               "totalTime":2100000001,
               "desc":_loc2_,
               "icon":_loc3_
            };
            UI.getInstance().content.buffPanel.addBuff(_loc6_);
         }
      }
   }
}


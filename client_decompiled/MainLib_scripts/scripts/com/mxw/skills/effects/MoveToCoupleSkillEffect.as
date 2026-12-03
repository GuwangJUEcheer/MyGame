package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.data.CoupleAttackInfo;
   import com.mxw.roles.Character;
   
   public class MoveToCoupleSkillEffect extends CoupleSkillEffect
   {
      
      public function MoveToCoupleSkillEffect(param1:CoupleAttackInfo)
      {
         var _loc3_:Character = null;
         var _loc4_:Object = null;
         super(param1);
         var _loc2_:Character = API.player;
         if(param1.charId == _loc2_.objectId)
         {
            _loc3_ = API.characterHandler.getCharacter(param1.taId);
            if(_loc3_ != null)
            {
               _loc4_ = _loc3_.getPosition();
               _loc2_.setFoothold(null,{
                  "x":_loc4_.x,
                  "y":_loc4_.y - 20
               });
               _loc2_.cameraTurnThisTick = true;
            }
         }
      }
   }
}


package com.mxw.skills.skills
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.numericalValue.FightValue;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class CommonAttack extends AbstractSkill
   {
      
      private static const _logger:ILogger = Log.getLogger("AttackSkill");
      
      public function CommonAttack(param1:int = 0)
      {
         super(param1);
         exeMovementActions = [MovementAction.JUMP,MovementAction.STAND,MovementAction.WALK];
         if(character.weaponInfo)
         {
            stances = Action.getActionsByWeaponAttack(character.weaponInfo.attack);
         }
      }
      
      public static function getNearestLifeObj(param1:Array) : AbstractLifeObject
      {
         var _loc6_:* = 0;
         var _loc7_:AbstractLifeObject = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:Number = NaN;
         var _loc2_:int = -1;
         var _loc3_:int = int(API.player.x);
         var _loc4_:int = int(API.player.y);
         var _loc5_:Number = int.MAX_VALUE;
         if(param1.length > 0)
         {
            _loc6_ = 0;
            while(_loc6_ < param1.length)
            {
               _loc7_ = param1[_loc6_];
               if(!_loc7_.inLayerNow)
               {
                  param1.splice(_loc6_--,1);
               }
               else
               {
                  _loc8_ = _loc7_.x;
                  _loc9_ = _loc7_.y;
                  _loc10_ = GeomUtil.getDistance(_loc3_,_loc4_,_loc8_,_loc9_);
                  if(_loc10_ < _loc5_)
                  {
                     _loc5_ = _loc10_;
                     _loc2_ = _loc6_;
                  }
               }
               _loc6_++;
            }
            if(_loc2_ != -1)
            {
               return param1.splice(_loc2_,1)[0];
            }
         }
         return null;
      }
      
      public static function getNearestMonsterInArea(param1:Array, param2:Rectangle) : Monster
      {
         var _loc7_:int = 0;
         var _loc8_:Monster = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Number = NaN;
         var _loc3_:int = -1;
         var _loc4_:int = int(API.world.player.x);
         var _loc5_:int = int(API.world.player.y);
         var _loc6_:Number = int.MAX_VALUE;
         if(param1.length > 0)
         {
            _loc7_ = 0;
            while(_loc7_ < param1.length)
            {
               _loc8_ = param1[_loc7_];
               if(!(!_loc8_.outerBodyRect || !_loc8_.outerBodyRect.intersects(param2)))
               {
                  _loc9_ = _loc8_.x;
                  _loc10_ = _loc8_.y;
                  _loc11_ = GeomUtil.getDistance(_loc4_,_loc5_,_loc9_,_loc10_);
                  if(_loc11_ < _loc6_)
                  {
                     _loc6_ = _loc11_;
                     _loc3_ = _loc7_;
                  }
               }
               _loc7_++;
            }
            if(_loc3_ == -1)
            {
               return null;
            }
            return param1.splice(_loc3_,1)[0];
         }
         return null;
      }
      
      public static function getAtkRect(param1:Character) : Rectangle
      {
         var _loc2_:Rectangle = param1.getDefaultAttackRect();
         _loc2_.y += param1.y;
         if(param1.direction == Direction.LEFT)
         {
            _loc2_.x += param1.x;
         }
         else
         {
            _loc2_.x = -_loc2_.right + param1.x;
         }
         return _loc2_;
      }
      
      public static function getNearestPlayerInArea(param1:Array, param2:Rectangle) : Character
      {
         var _loc7_:int = 0;
         var _loc8_:Character = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Number = NaN;
         var _loc3_:int = -1;
         var _loc4_:int = int(API.world.player.x);
         var _loc5_:int = int(API.world.player.y);
         var _loc6_:Number = int.MAX_VALUE;
         if(param1.length > 0)
         {
            _loc7_ = 0;
            while(_loc7_ < param1.length)
            {
               _loc8_ = param1[_loc7_];
               if(!(!_loc8_.outerBodyRect || !_loc8_.outerBodyRect.intersects(param2)))
               {
                  _loc9_ = _loc8_.x;
                  _loc10_ = _loc8_.y;
                  _loc11_ = GeomUtil.getDistance(_loc4_,_loc5_,_loc9_,_loc10_);
                  if(_loc11_ < _loc6_)
                  {
                     _loc6_ = _loc11_;
                     _loc3_ = _loc7_;
                  }
               }
               _loc7_++;
            }
            if(_loc3_ == -1)
            {
               return null;
            }
            return param1.splice(_loc3_,1)[0];
         }
         return null;
      }
      
      public static function getAttackInfo(param1:Character, param2:int, param3:int, param4:int = 0) : PlayerAttackInfo
      {
         var _loc5_:PlayerAttackInfo = new PlayerAttackInfo();
         _loc5_.skillId = param4;
         _loc5_.skillLevel = 1;
         _loc5_.charId = param1.objectId;
         _loc5_.stance = param2;
         _loc5_.direction = param1.direction;
         _loc5_.tag = param3;
         _loc5_.atk = FightValue.atk;
         var _loc6_:AbstractLifeObject = API.targetHandler.curTarget;
         API.targetHandler.petTarget = _loc6_;
         if(_loc6_ is Monster)
         {
            _loc5_.mobs = [_loc6_.objectId];
            _loc5_.players = [];
         }
         else if(_loc6_ is Character)
         {
            _loc5_.players = [_loc6_.objectId];
            _loc5_.mobs = [];
         }
         return _loc5_;
      }
      
      public static function getNearMonsterByPoint(param1:Point, param2:Array) : Monster
      {
         var _loc7_:int = 0;
         var _loc8_:Monster = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Number = NaN;
         var _loc3_:int = 0;
         var _loc4_:int = param1.x;
         var _loc5_:int = param1.y;
         var _loc6_:Number = int.MAX_VALUE;
         if(param2.length > 0)
         {
            _loc7_ = 1;
            while(_loc7_ < param2.length)
            {
               _loc8_ = param2[_loc7_];
               _loc9_ = _loc8_.x;
               _loc10_ = _loc8_.y;
               _loc11_ = GeomUtil.getDistance(_loc4_,_loc5_,_loc9_,_loc10_);
               if(_loc11_ < _loc6_)
               {
                  _loc6_ = _loc11_;
                  _loc3_ = _loc7_;
               }
               _loc7_++;
            }
            return param2.splice(_loc3_,1)[0];
         }
         return null;
      }
      
      public static function toArray(param1:Dictionary) : Array
      {
         var _loc3_:AbstractLifeObject = null;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            _loc2_.push(_loc3_);
         }
         return _loc2_;
      }
      
      override protected function getSkillStance() : int
      {
         return character.getNextAttackAction();
      }
      
      protected function checkStatus() : Boolean
      {
         if(character.movementAction != MovementAction.JUMP)
         {
            character.setVelocity({"x":0});
         }
         return true;
      }
      
      public function commonAttack() : void
      {
         var _loc2_:Rectangle = null;
         var _loc3_:PlayerAttackInfo = null;
         var _loc1_:Character = API.player;
         var _loc4_:Point = new Point();
         _loc4_.x = _loc1_.x + (_loc1_.direction == Direction.LEFT ? -1 : 1) * 10;
         _loc4_.y = _loc1_.y - 30;
         _loc2_ = CommonAttack.getAtkRect(_loc1_);
         _loc3_ = CommonAttack.getAttackInfo(_loc1_,_loc1_.action,0);
         API.client.requestPlayerAttackInfo(_loc3_);
         API.attackHandler.addAttack(_loc3_);
      }
      
      override protected function hitTest() : void
      {
         if(!this.checkStatus())
         {
            return;
         }
         character.setMovementAction(useStance,false);
         character.setStance(useStance);
         this.commonAttack();
      }
   }
}


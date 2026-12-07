package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.map.path.Joint;
   import com.mxw.map.path.PathFinder;
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.executes.AttackExecute;
   import com.mxw.roles.ai.utils.FrameManage;
   import com.mxw.roles.enums.MobAction;
   import flash.display.Graphics;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class MonsterPathHandler
   {
      
      private var nodeList:Array;
      
      public var isPathing:Boolean = false;
      
      private var _monster:Monster;
      
      private var pathFinder:PathFinder;
      
      private var _curNodeIndex:int;
      
      public function MonsterPathHandler(param1:Monster)
      {
         super();
         this._monster = param1;
      }
      
      public function get curDestNode() : PathPosition
      {
         return this.nodeList[this._curNodeIndex];
      }
      
      private function preparePath(param1:Point) : void
      {
         var _loc6_:Point = null;
         var _loc7_:Point = null;
         var _loc9_:Graphics = null;
         var _loc10_:Point = null;
         var _loc11_:TextField = null;
         var _loc12_:Point = null;
         param1.x = Math.max(API.map.leftUsefulX + 10,param1.x);
         param1.x = Math.min(API.map.rightUsefulX - 10,param1.x);
         var _loc2_:Point = new Point(this._monster.x,this._monster.y);
         var _loc3_:Point = param1;
         if(this.pathFinder == null || this.pathFinder.mapData.id != API.map.data.id)
         {
            this.pathFinder = new PathFinder(API.map.data);
         }
         this._curNodeIndex = 0;
         var _loc4_:Array = this.pathFinder.getPath(_loc2_,_loc3_);
         if(_loc4_.length == 0)
         {
            return;
         }
         var _loc5_:* = 0;
         var _loc8_:int = 0;
         while(_loc8_ < _loc4_.length)
         {
            _loc7_ = this.nodeList.length > 0 ? this.nodeList[this.nodeList.length - 1].point : new Point(this._monster.x,this._monster.y);
            if(_loc4_[_loc8_] is Joint)
            {
               _loc6_ = Joint(_loc4_[_loc8_]).fromPosition;
               if(_loc6_)
               {
                  var _loc13_:Number;
                  this.nodeList[_loc13_ = _loc5_++] = new PathPosition(_loc6_,null,_loc6_.x > _loc7_.x ? Joint.WALK_RIGHT : Joint.WALK_LEFT);
                  var _loc14_:Number;
                  this.nodeList[_loc14_ = _loc5_++] = new PathPosition(Joint(_loc4_[_loc8_]).toPosition,Joint(_loc4_[_loc8_]).toBodyhold,Joint(_loc4_[_loc8_]).method);
               }
               else
               {
                  this.nodeList[_loc13_ = _loc5_++] = new PathPosition(Joint(_loc4_[_loc8_]).toPosition,Joint(_loc4_[_loc8_]).toBodyhold,Joint(_loc4_[_loc8_]).method);
               }
            }
            else if(_loc4_[_loc8_] is Point)
            {
               _loc6_ = _loc4_[_loc8_];
               this.nodeList[_loc13_ = _loc5_++] = new PathPosition(_loc6_,null,_loc6_.x > _loc7_.x ? Joint.WALK_RIGHT : Joint.WALK_LEFT);
            }
            _loc8_++;
         }
         if(Config.DEBUG_MONSTER_PATH)
         {
            _loc9_ = API.map.effectsLayer.graphics;
            _loc9_.clear();
            _loc8_ = 0;
            while(_loc8_ < this.nodeList.length)
            {
               _loc10_ = this.nodeList[_loc8_].point;
               if(_loc8_ > 0)
               {
                  _loc12_ = this.nodeList[_loc8_ - 1].point;
               }
               _loc9_.lineStyle(3,16711680);
               _loc9_.drawCircle(_loc10_.x,_loc10_.y,5);
               _loc11_ = new TextField();
               _loc11_.textColor = 16777215;
               _loc11_.text = this.nodeList[_loc8_].act;
               _loc11_.x = _loc10_.x;
               _loc11_.y = _loc10_.y;
               API.map.effectsLayer.addChild(_loc11_);
               if(_loc12_)
               {
                  _loc9_.moveTo(_loc12_.x,_loc12_.y);
                  _loc9_.lineTo(_loc10_.x,_loc10_.y);
               }
               _loc8_++;
            }
         }
      }
      
      private function moveToNode(param1:PathPosition) : void
      {
         var _loc2_:Object = null;
         switch(param1.act)
         {
            case Joint.WALK_LEFT:
               if(this._monster.x <= param1.point.x)
               {
                  this._monster.setFoothold(param1.foothold,param1.point);
                  _loc2_ = FrameManage.AddFrame_Stand(this._monster.direction);
                  ++this._curNodeIndex;
               }
               else if(this._monster.leftBlock)
               {
                  _loc2_ = FrameManage.AddFrame_Stand(this._monster.direction);
                  ++this._curNodeIndex;
               }
               else
               {
                  _loc2_ = FrameManage.AddFrame_Move_HaveVelocity(Direction.LEFT,new Point(-this._monster.walkSpeed,0));
               }
               break;
            case Joint.WALK_RIGHT:
               if(this._monster.x >= param1.point.x)
               {
                  this._monster.setFoothold(param1.foothold,param1.point);
                  _loc2_ = FrameManage.AddFrame_Stand(this._monster.direction);
                  ++this._curNodeIndex;
               }
               else if(this._monster.rightBlock)
               {
                  _loc2_ = FrameManage.AddFrame_Stand(this._monster.direction);
                  ++this._curNodeIndex;
               }
               else
               {
                  _loc2_ = FrameManage.AddFrame_Move_HaveVelocity(Direction.RIGHT,new Point(this._monster.walkSpeed,0));
               }
               break;
            case Joint.JUMP_RIGHT:
            case Joint.JUMP_LEFT:
            case Joint.JUMP_UP:
            case Joint.JUMP_DOWN:
            case Joint.CLIMB_UP:
            case Joint.CLIMB_DOWN:
               this._monster.setFoothold(param1.foothold,param1.point);
               _loc2_ = FrameManage.AddFrame_Stand(this._monster.direction);
               ++this._curNodeIndex;
               API.monsterHandler.addMonsterFlashEffect(this._monster);
               break;
            default:
               if(this._monster.angroAtPlayer && !this._monster.canJumpNow() && this._monster.mobInfo.ai == 0)
               {
                  this._monster.aiState = MonsterParameter.STATE_MOVE_BACK;
                  _loc2_ = FrameManage.AddFrame_MoveBack(this._monster.direction,this._monster.velocity);
                  this.isPathing = false;
                  this.pathFind(this._monster.birthPoint);
               }
               else
               {
                  this._monster.setFoothold(param1.foothold,param1.point);
                  _loc2_ = FrameManage.AddFrame_Stand(this._monster.direction);
                  ++this._curNodeIndex;
                  API.monsterHandler.addMonsterFlashEffect(this._monster);
               }
         }
         if(_loc2_)
         {
            this.executeScript(_loc2_);
         }
      }
      
      private function executeScript(param1:Object) : void
      {
         if(Boolean(param1.x) && Boolean(param1.y))
         {
            this._monster.setVelocity({
               "x":param1.x,
               "y":param1.y
            });
         }
         else if(param1.x)
         {
            this._monster.setVelocity({
               "x":param1.x,
               "y":0
            });
         }
         else if(param1.y)
         {
            this._monster.setVelocity({
               "x":0,
               "y":param1.y
            });
         }
         else
         {
            this._monster.setVelocity({
               "x":0,
               "y":0
            });
         }
         if(param1.hasOwnProperty("direction"))
         {
            this._monster.direction = param1.direction;
         }
         if(param1.movementAction)
         {
            this._monster.movementAction = param1.movementAction;
         }
         if(param1["angroAtPlayer"] == true || param1["angroAtPlayer"] == false)
         {
            if(this._monster.angroAtPlayer && !param1["angroAtPlayer"])
            {
               API.client.requestStopMonsterAggro(this._monster.objectId);
            }
            this._monster.angroAtPlayer = param1["angroAtPlayer"];
         }
         if(this._monster.aiState == MonsterParameter.STATE_ANGRO && AttackExecute.getInstance().canFireSkillTo(this._monster,API.player))
         {
            this.isPathing = false;
         }
         if(Config.DEBUG_AI)
         {
            if(!this._monster.aiText)
            {
               this._monster.aiText = new TextField();
               this._monster.aiText.mouseEnabled = false;
               this._monster.aiText.x = -20;
               this._monster.aiText.y = 20;
               this._monster.aiText.backgroundColor = 0;
               this._monster.aiText.textColor = 16777215;
               this._monster.addChild(this._monster.aiText);
            }
            switch(this._monster.aiState)
            {
               case MonsterParameter.STATE_ANGRO:
                  this._monster.aiText.text = "战斗状态";
                  break;
               case MonsterParameter.STATE_MOVE_BACK:
                  this._monster.aiText.text = "回家状态";
                  break;
               case MonsterParameter.STATE_MOVE_FREE:
                  this._monster.aiText.text = "自由状态";
            }
         }
      }
      
      public function stopPathing() : void
      {
         this.isPathing = false;
         var _loc1_:Object = FrameManage.AddFrame_Stand(this._monster.direction);
         this.executeScript(_loc1_);
      }
      
      public function tick(param1:int) : void
      {
         if(!this.isPathing)
         {
            return;
         }
         if(this._curNodeIndex >= this.nodeList.length)
         {
            this.stopPathing();
         }
         else
         {
            this.moveToNode(this.curDestNode);
         }
      }
      
      public function pathFind(param1:Object) : void
      {
         if(this._monster.movementAction == MobAction.stand || this._monster.movementAction == MobAction.move)
         {
            this.nodeList = [];
            this.isPathing = true;
            this.preparePath(new Point(param1["x"],param1["y"]));
         }
      }
   }
}

import com.mxw.common.API;
import com.mxw.map.data.Foothold;
import com.mxw.map.path.Bodyhold;
import flash.geom.Point;

class PathPosition
{
   
   public var point:Point;
   
   public var act:int;
   
   public var foothold:Foothold;
   
   public function PathPosition(param1:Point, param2:Bodyhold = null, param3:int = 0)
   {
      super();
      this.point = param1;
      this.foothold = API.map.data.helper.getFootholdBelow(new Point(this.point.x,this.point.y - 20));
      this.act = param3;
   }
}

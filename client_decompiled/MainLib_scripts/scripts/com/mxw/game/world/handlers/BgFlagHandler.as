package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.ui.GeneralInternalLoading;
   import com.mxw.data.war.WarFlag;
   import com.mxw.data.war.WarFlagColor;
   import com.mxw.map.Map;
   import com.mxw.roles.BgFlag;
   import com.mxw.roles.Character;
   import com.mxw.roles.avatar.PickableGameObject;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   
   public class BgFlagHandler
   {
      
      private var _items:Dictionary;
      
      private var myFlagColor:int = -1;
      
      private var pickingTime:int = 0;
      
      public var pickTarget:PickableGameObject;
      
      public var isPlayer2Pick:Boolean = false;
      
      private var loading:GeneralInternalLoading;
      
      public function BgFlagHandler()
      {
         super();
         this._items = new Dictionary();
      }
      
      public static function getInstance() : BgFlagHandler
      {
         return InstanceManager.createSingletonInstance(BgFlagHandler);
      }
      
      private function tickPicking(param1:int) : void
      {
         var _loc2_:Character = null;
         if(this.isPlayer2Pick)
         {
            _loc2_ = API.player;
            if(GeomUtil.getDistance(_loc2_.x,_loc2_.y,this.pickTarget.x,this.pickTarget.y) < 100 && (_loc2_.movementAction == MovementAction.STAND || _loc2_.movementAction == MovementAction.WALK))
            {
               this.isPlayer2Pick = false;
               if(this.loading == null)
               {
                  if(API.player.isDarkSight)
                  {
                     API.client.requestCancelHide();
                  }
                  _loc2_.stopPathFind();
                  this.loading = new GeneralInternalLoading();
                  this.loading.percent = 0;
                  this.loading.text = this.pickTarget.pickDesc;
                  API.stage.addChild(this.loading);
                  this.loading.x = Config.STAGE_WIDTH / 2;
                  this.loading.y = Config.STAGE_HEIGHT / 2;
               }
            }
         }
         if(this.loading != null)
         {
            this.pickingTime += param1;
            this.loading.percent = Math.min(100,this.pickingTime * 100 / this.pickTarget.duration);
            if(this.loading.percent > 98)
            {
               this.stopPicking();
               this.pickTarget.onPick();
            }
            else if(API.player.movementAction != MovementAction.STAND && API.player.movementAction != MovementAction.WALK)
            {
               this.stopPicking();
            }
         }
      }
      
      public function release() : void
      {
         var _loc1_:BgFlag = null;
         for each(_loc1_ in this._items)
         {
            _loc1_.release();
            delete this._items[_loc1_.objectId];
         }
      }
      
      public function setMyFlagColor(param1:int) : void
      {
         switch(param1)
         {
            case 0:
               this.myFlagColor = WarFlagColor.YELLOW;
               break;
            case 1:
               this.myFlagColor = WarFlagColor.BLUE;
         }
      }
      
      public function removeFlag(param1:int) : void
      {
         var _loc2_:BgFlag = this._items[param1];
         if(_loc2_ != null)
         {
            _loc2_.release();
            delete this._items[param1];
         }
         SmallMapHandler.getInstance().removeFlag(param1);
      }
      
      public function canPick(param1:BgFlag) : Boolean
      {
         if(param1.flagColor == this.myFlagColor)
         {
            return false;
         }
         return true;
      }
      
      public function updateFlag(param1:int, param2:int) : void
      {
         var _loc3_:BgFlag = this.getFlag(param1);
         if(_loc3_ != null)
         {
            _loc3_.setFlagColor(param2);
         }
         SmallMapHandler.getInstance().updateFlag(param1,param2);
      }
      
      public function shortcutGotoPickFlag() : Boolean
      {
         var _loc6_:BgFlag = null;
         var _loc1_:Boolean = false;
         var _loc2_:int = int(API.player.x);
         var _loc3_:int = int(API.player.y);
         var _loc4_:int = 300;
         var _loc5_:Rectangle = new Rectangle(_loc2_ - _loc4_ / 2,_loc3_ - _loc4_ / 2,_loc4_,_loc4_);
         for each(_loc6_ in this._items)
         {
            if(_loc5_.contains(_loc6_.x,_loc6_.y))
            {
               if(!this.isMyFlag(_loc6_.color))
               {
                  this.startToPick(_loc6_);
                  _loc1_ = true;
               }
               break;
            }
         }
         return _loc1_;
      }
      
      private function isMyFlag(param1:int) : Boolean
      {
         var _loc2_:int = KuaFuManager.getInstance().team == KuaFuManager.YELLOW_TEAM ? WarFlagColor.YELLOW : WarFlagColor.BLUE;
         return param1 == _loc2_;
      }
      
      public function getFlag(param1:int) : BgFlag
      {
         var _loc2_:BgFlag = null;
         for each(_loc2_ in this._items)
         {
            if(_loc2_.objectId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:BgFlag = null;
         for each(_loc2_ in this._items)
         {
            _loc2_.tick(param1);
         }
         this.tickPicking(param1);
      }
      
      public function addFlag(param1:WarFlag) : void
      {
         var _loc2_:BgFlag = null;
         if(Map.getInstance().data.id == param1.mapid && !this._items[param1.objectId])
         {
            _loc2_ = new BgFlag(param1.color,param1.objectId,param1.position);
            this._items[param1.objectId] = _loc2_;
            SmallMapHandler.getInstance().addFlag(param1);
         }
      }
      
      public function startToPick(param1:PickableGameObject) : void
      {
         var _loc2_:Character = API.player;
         if(!this.isPlayer2Pick)
         {
            API.targetHandler.stopEverything();
            if(_loc2_.movementAction == MovementAction.STAND || _loc2_.movementAction == MovementAction.SIT0)
            {
               this.isPlayer2Pick = true;
               this.pickTarget = param1;
               _loc2_.pathFind(this.pickTarget.x,this.pickTarget.y - 30);
            }
         }
      }
      
      public function stopPicking() : void
      {
         if(this.loading != null)
         {
            API.stage.removeChild(this.loading);
            this.loading = null;
            this.pickingTime = 0;
         }
         this.isPlayer2Pick = false;
      }
   }
}


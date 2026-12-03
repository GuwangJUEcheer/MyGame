package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.marry.MarryTableInfo;
   import com.mxw.game.world.World;
   import com.mxw.map.Map;
   import com.mxw.map.data.Foothold;
   import com.mxw.roles.MarryTable;
   import com.mxw.roles.avatar.MarryTableSprite;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class MarryTableHandler extends AbstractHandler
   {
      
      protected var _marryTables:Dictionary = new Dictionary();
      
      public function MarryTableHandler()
      {
         super();
      }
      
      public static function getInstance() : MarryTableHandler
      {
         return InstanceManager.createSingletonInstance(MarryTableHandler);
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:MarryTable = null;
         var _loc3_:* = undefined;
         for(_loc3_ in this._marryTables)
         {
            _loc2_ = this._marryTables[_loc3_];
            _loc2_.tick(param1);
         }
      }
      
      private function onclickTable(param1:MouseEvent) : void
      {
         var _loc2_:MarryTable = MarryTableSprite(param1.currentTarget).parent as MarryTable;
         _loc2_.globalClick();
      }
      
      public function get marryTables() : Dictionary
      {
         return this._marryTables;
      }
      
      public function removeMarryTable(param1:int) : void
      {
         var _loc3_:TargetHandler = null;
         var _loc2_:MarryTable = this._marryTables[param1];
         if(_loc2_ != null)
         {
            _loc3_ = TargetHandler.getInstance();
            if(_loc3_.curTarget == _loc2_)
            {
               _loc3_.curTarget = null;
            }
            if(_loc3_.viewTarget == _loc2_)
            {
               _loc3_.viewTarget = null;
            }
            if(_loc3_.petTarget == _loc2_)
            {
               _loc3_.petTarget = null;
            }
            if(_loc3_.mouseOverTarget == _loc2_)
            {
               _loc3_.mouseOverTarget = null;
            }
            ALayerManager.getInstance().removeChild(_loc2_);
            if(_loc2_ == World.getInstance().globalOverTarget)
            {
               _loc2_.handleOutMe();
            }
            if(_loc2_.mAnimation.hasEventListener(MouseEvent.CLICK))
            {
               _loc2_.mAnimation.removeEventListener(MouseEvent.CLICK,this.onclickTable);
            }
            delete this._marryTables[param1];
            _loc2_ = null;
         }
      }
      
      public function addMarryTable(param1:Array) : void
      {
         var _loc2_:MarryTableInfo = null;
         var _loc3_:MarryTable = null;
         var _loc4_:Foothold = null;
         this.removeAll();
         for each(_loc2_ in param1)
         {
            if(this._marryTables[_loc2_.marryTable_id])
            {
               return;
            }
            if(_loc2_.map_id != Map.getInstance().data.id)
            {
               return;
            }
            _loc3_ = new MarryTable(_loc2_);
            _loc3_.objectId = _loc2_.marryTable_id;
            _loc3_.x = _loc2_.x;
            _loc3_.y = _loc2_.y;
            _loc4_ = Map.getInstance().data.helper.getFootholdBelow(new Point(_loc3_.x,_loc3_.y - 30));
            if(_loc4_ != null)
            {
               _loc3_.currFoothold = _loc4_;
            }
            else
            {
               _loc3_.currFootholdId = 1;
            }
            this._marryTables[_loc2_.marryTable_id] = _loc3_;
            _loc3_.mAnimation.addEventListener(MouseEvent.CLICK,this.onclickTable,false,0,true);
         }
      }
      
      public function updateMarryTable(param1:MarryTableInfo) : void
      {
         delete this._marryTables[param1.marryTable_id];
         this._marryTables[param1.marryTable_id] = param1;
      }
      
      public function canTalkToTable(param1:int) : Boolean
      {
         var _loc2_:MarryTable = this._marryTables[param1];
         if(Boolean([MovementAction.STAND,MovementAction.WALK,MovementAction.SIT0,MovementAction.SIT1].indexOf(API.player.movementAction) != -1) && Boolean(API.player.grounded) && Boolean(API.player.landed) && API.player.currFoothold != null)
         {
            if(_loc2_)
            {
               return _loc2_.canPlayerTalkToMe();
            }
         }
         return false;
      }
      
      public function tbRequestCanJiaMarryTable(param1:int) : void
      {
         var _loc2_:MarryTable = this.getMarryTable(param1);
         MarryTableManager.getInstance().mPlayerName = _loc2_.info.mPlayer_name;
         MarryTableManager.getInstance().nPlayerName = _loc2_.info.nPlayer_name;
         MarryTableManager.getInstance().marryType = _loc2_.info.marry_type;
         MarryTableManager.getInstance().marryCannel = _loc2_.info.channel;
         MarryTableManager.getInstance().canJiaWinid = _loc2_.info.marryTable_id;
         MarryTableManager.getInstance().requestCanJiaMarryTable(_loc2_.info.mPlayer_id,_loc2_.info.marryTable_id,_loc2_.info.channel);
         TargetHandler.getInstance().viewTarget = _loc2_;
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:MarryTable = null;
         for(_loc1_ in this._marryTables)
         {
            _loc2_ = this._marryTables[_loc1_];
            if(_loc2_)
            {
               this.removeMarryTable(_loc1_);
            }
         }
         API.ui.content.showMarryCanJiaWindow(false);
      }
      
      public function getMarryTable(param1:int) : MarryTable
      {
         return this._marryTables[param1];
      }
   }
}


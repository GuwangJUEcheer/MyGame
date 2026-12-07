package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.GeneralInternalLoading;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.enums.EquipAptitudeType;
   import com.mxw.data.item.ItemDropInfo;
   import com.mxw.data.item.RemoveItemInfo;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.world.dropItems.DropItemSprite;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.enums.MovementAction;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class DropItemHandler extends AbstractHandler
   {
      
      private static const _logger:ILogger = Log.getLogger("DropItemHandler");
      
      private static const LOCK_PICK_UP:int = 5000;
      
      public static const CAPTURE_TIME:int = 5000;
      
      public var _dropItems:Dictionary = new Dictionary();
      
      public var isStrict:Boolean = false;
      
      private var captureLoading:GeneralInternalLoading;
      
      private var pickitemTimeLimit:int = 0;
      
      private var _hasPickUpDic:Dictionary = new Dictionary();
      
      private var _itemDic:Dictionary = new Dictionary(true);
      
      private var PICK_ITEM_TIME_LIMIT:int = 200;
      
      public var _dropItemsPickUp:Dictionary = new Dictionary();
      
      private var _curItemGoToPickUp:DropItemSprite;
      
      private var timeLeftCaptureSword:int;
      
      private var captureTarget:DropItemSprite;
      
      public function DropItemHandler()
      {
         this.initClass();
         super();
      }
      
      public static function getInstance() : DropItemHandler
      {
         return InstanceManager.createSingletonInstance(DropItemHandler);
      }
      
      public function resetCurItemGotoPickup() : void
      {
         this._curItemGoToPickUp = null;
      }
      
      private function pickItemLose(param1:DropItemSprite) : void
      {
         if(param1.touchUp && param1.x < API.player.x + 200 && param1.x > API.player.x - 200 && param1.y < API.player.y + 200 && param1.y > API.player.y - 200 && this.canItemPickup(param1,false) && param1.touchPlayerNow())
         {
            this.pickDropItem(param1,false);
         }
      }
      
      public function removeDropItemOwner(param1:int) : void
      {
         var _loc2_:DropItemSprite = this._dropItems[param1];
         if(_loc2_)
         {
            _loc2_.ownerCharId = 0;
         }
      }
      
      public function refreshPickTime() : void
      {
         this.pickitemTimeLimit = 0;
      }
      
      public function getOnePickableDropItem() : DropItemSprite
      {
         var _loc4_:DropItemSprite = null;
         var _loc5_:Boolean = false;
         var _loc6_:Number = Number(NaN);
         var _loc1_:MovieClip = API.player;
         var _loc2_:DropItemSprite = null;
         var _loc3_:Number = Number.MAX_VALUE;
         for each(_loc4_ in this._dropItems)
         {
            if(!_loc4_.touchUp)
            {
               if(!_loc4_.isShenQiKufu)
               {
                  _loc5_ = this.canItemPickup(_loc4_);
                  _loc6_ = GeomUtil.getDistance(_loc4_.x,_loc4_.y,_loc1_.x,_loc1_.y);
                  if(_loc5_ && _loc6_ < _loc3_)
                  {
                     _loc3_ = _loc6_;
                     _loc2_ = _loc4_;
                  }
               }
            }
         }
         return _loc2_;
      }
      
      public function getDropItem(param1:int) : DropItemSprite
      {
         return this._dropItems[param1];
      }
      
      public function gotoPickUpItem(param1:DropItemSprite) : void
      {
         var _loc2_:Boolean = false;
         if(!API.gameKey.canPlayerMove())
         {
            return;
         }
         if(API.player.isDie)
         {
            return;
         }
         if(this._curItemGoToPickUp != param1)
         {
            Util.CE_Init();
            this._curItemGoToPickUp = param1;
            if(API.player.healPartnerId != 0 && API.player.movementAction == MovementAction.SIT1)
            {
               API.gameKey.setKeyControl(1,0);
               API.ui.showMessageDialog(LangUtil.get("DROPITEMHANDLER_NOTICE_3"),API.stage,this.__confirm,true,1 | 2);
               return;
            }
            _loc2_ = GeomUtil.getDistance(this._curItemGoToPickUp.x,this._curItemGoToPickUp.y,API.player.x,API.player.y) < 50 && Util.CE_Mark();
            if(_loc2_)
            {
               Util.CE_Check();
               API.dropItemHandler.pickDropItem(this._curItemGoToPickUp);
               this._curItemGoToPickUp = null;
            }
            else
            {
               API.player.pathFind(this._curItemGoToPickUp.x,this._curItemGoToPickUp.y - 5);
            }
         }
      }
      
      private function tickCaptureSword(param1:int) : void
      {
         if(this.nowCapturingSword)
         {
            this.timeLeftCaptureSword -= param1;
            if(this.timeLeftCaptureSword <= 0)
            {
               Client.getInstance().requestItemPickup(this.captureTarget.itemObjId);
               this.stopCaptureSword();
            }
            else if(this.captureLoading)
            {
               this.captureLoading.percent = Math.floor(100 - this.timeLeftCaptureSword * 100 / CAPTURE_TIME);
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:DropItemSprite = null;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         for(_loc3_ in this._dropItems)
         {
            _loc2_ = this._dropItems[_loc3_];
            _loc2_.tick(param1);
            if(_loc2_.dispairDirectly && _loc2_.dispairEnd)
            {
               delete this._dropItems[_loc3_];
               ALayerManager.getInstance().removeChild(_loc2_);
               if(_loc2_ == API.world.globalOverTarget)
               {
                  _loc2_.handleOutMe();
               }
            }
            if(this.isStrict)
            {
               this.pickItemStrict(_loc2_);
            }
            else if(API.map.nowInNotFindPathMap)
            {
               this.pickItemInARect(_loc2_);
               this.pickItemLose(_loc2_);
            }
            else
            {
               this.pickItemLose(_loc2_);
            }
         }
         for(_loc4_ in this._dropItemsPickUp)
         {
            _loc2_ = this._dropItemsPickUp[_loc4_];
            if(_loc2_.pickupEnd)
            {
               delete this._dropItemsPickUp[_loc4_];
               ALayerManager.getInstance().removeChild(_loc2_);
               _loc2_.handleOutMe();
            }
            else
            {
               _loc2_.tick(param1);
            }
         }
         for(_loc5_ in this._hasPickUpDic)
         {
            this._hasPickUpDic[_loc5_] -= param1;
         }
         for(_loc6_ in this._hasPickUpDic)
         {
            if(this._hasPickUpDic[_loc6_] <= 0)
            {
               delete this._hasPickUpDic[_loc6_];
            }
         }
         if(this.pickitemTimeLimit > 0)
         {
            this.pickitemTimeLimit -= param1;
         }
         this.tickItemGotoPickUp(param1);
         this.tickCaptureSword(param1);
      }
      
      public function positionCaptureLoading() : void
      {
         if(this.nowCapturingSword && Boolean(this.captureLoading))
         {
            this.captureLoading.x = Config.STAGE_WIDTH / 2;
            this.captureLoading.y = Config.STAGE_HEIGHT / 2;
         }
      }
      
      public function petPickDropItem(param1:DropItemSprite, param2:Number) : void
      {
         if(this.canItemPickup(param1))
         {
            this.pickitemTimeLimit = this.PICK_ITEM_TIME_LIMIT;
            this._hasPickUpDic[param1.itemObjId] = LOCK_PICK_UP;
            Client.getInstance().requestPetPickUp(param2,param1.itemObjId);
         }
         else if(this.pickitemTimeLimit <= 0 && param1.canPickUp && !this._hasPickUpDic[param1.itemObjId] && param1.ownerCharId != 0 && !DataCenter.getInstance().isInTroop(param1.ownerCharId) && param1.ownerCharId != DataCenter.getInstance().stats.id)
         {
            API.ui.addNotice(LangUtil.get("DROPITEMHANDLER_NOTICE_4"));
         }
      }
      
      public function getRectPickableDropItemArr(param1:Point, param2:int) : Array
      {
         var _loc4_:DropItemSprite = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc3_:Array = new Array();
         if(API.dataCenter.isPackgeFull())
         {
            return _loc3_;
         }
         for each(_loc4_ in this._dropItems)
         {
            _loc5_ = param1.x - _loc4_.x;
            _loc6_ = param1.y - _loc4_.y;
            if(Math.abs(_loc6_) <= 30)
            {
               if(!(param2 > 0 && _loc5_ >= 0))
               {
                  if(!(param2 < 0 && _loc5_ < 0))
                  {
                     if(Math.abs(_loc5_) < Math.abs(param2) && this.canItemPickup(_loc4_) && !_loc4_.touchUp)
                     {
                        _loc3_.push(_loc4_);
                     }
                  }
               }
            }
         }
         return _loc3_;
      }
      
      public function get nowCapturingSword() : Boolean
      {
         return this.captureTarget != null;
      }
      
      private function removeItem(param1:int) : void
      {
         var _loc2_:DropItemSprite = this._dropItems[param1];
         if(_loc2_)
         {
            ALayerManager.getInstance().removeChild(_loc2_);
            if(this.captureTarget == _loc2_)
            {
               this.stopCaptureSword();
            }
            if(_loc2_ == API.world.globalOverTarget)
            {
               _loc2_.handleOutMe();
            }
            delete this._dropItems[param1];
            delete this._itemDic[param1];
            if(this._hasPickUpDic[param1])
            {
               delete this._hasPickUpDic[param1];
            }
            if(Boolean(this._curItemGoToPickUp) && param1 == this._curItemGoToPickUp.itemObjId)
            {
               this._curItemGoToPickUp = null;
            }
         }
         else
         {
            _logger.debug("dropitem removed failure, no such objectId = {0}",param1);
         }
      }
      
      private function removeItemPickUp(param1:int, param2:AbstractLifeObject) : void
      {
         var _loc3_:DropItemSprite = this._dropItems[param1];
         if(_loc3_)
         {
            if(!this._dropItemsPickUp[param1])
            {
               this._dropItemsPickUp[param1] = _loc3_;
               _loc3_.nowPickUping = true;
               _loc3_.picker = param2;
            }
            if(_loc3_.touchUp && param2 == API.player)
            {
            }
            delete this._dropItems[param1];
            if(this._hasPickUpDic[param1])
            {
               delete this._hasPickUpDic[param1];
            }
            if(Boolean(this._curItemGoToPickUp) && param1 == this._curItemGoToPickUp.itemObjId)
            {
               this._curItemGoToPickUp = null;
            }
         }
      }
      
      public function startCaptureSwordNow(param1:DropItemSprite) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(!param1.isShenQiKufu)
         {
            return;
         }
         if(this.captureTarget == param1)
         {
            return;
         }
         this.stopCaptureSword();
         this.timeLeftCaptureSword = CAPTURE_TIME;
         this.captureTarget = param1;
         if(!this.captureLoading)
         {
            this.captureLoading = new GeneralInternalLoading();
         }
         this.captureLoading.text = LangUtil.get("DROPITEMHANDLER_NOTICE_5");
         this.captureLoading.percent = 0;
         API.stage.addChild(this.captureLoading);
         this.positionCaptureLoading();
      }
      
      private function pickItemStrict(param1:DropItemSprite) : void
      {
         if(param1.touchUp && API.player.x < param1.x + 50 && API.player.x > param1.x - 5 && API.player.y < param1.y + 50 && API.player.y > param1.y - 5 && this.canItemPickup(param1,false) && param1.touchPlayerNow())
         {
            this.pickDropItem(param1,false);
         }
      }
      
      public function removeDropItem(param1:RemoveItemInfo) : void
      {
         if(param1.animation == RemoveItemInfo.ANIMATION_PICKUP)
         {
            if(!param1.pet)
            {
               this.removeItemPickUp(param1.oid,CharacterHandler.getInstance().getCharacter(param1.cid));
            }
            else
            {
               this.removeItemPickUp(param1.oid,PetHandler.getInstance().getPet(param1.cid));
            }
         }
         else
         {
            this.removeItem(param1.oid);
         }
         if(Boolean(this._curItemGoToPickUp) && param1.oid == this._curItemGoToPickUp.itemObjId)
         {
            this._curItemGoToPickUp = null;
         }
      }
      
      private function initClass() : void
      {
      }
      
      private function pickItemInARect(param1:DropItemSprite) : void
      {
         var _loc4_:Number = Number(NaN);
         var _loc5_:Number = Number(NaN);
         var _loc2_:Rectangle = new Rectangle(API.player.x - 20,API.player.y - 42,42,42);
         var _loc3_:Rectangle = new Rectangle(param1.x - 17,param1.y - 17,34,34);
         if(param1.touchUp && _loc2_.intersects(_loc3_))
         {
            _loc4_ = getTimer();
            _loc5_ = 0;
            if(this._itemDic[param1.itemObjId])
            {
               _loc5_ = Number(this._itemDic[param1.itemObjId]);
            }
            this._itemDic[param1.itemObjId] = _loc4_;
            if(_loc4_ - _loc5_ < 1000)
            {
               return;
            }
            API.player.onTouchItem(param1.itemid);
         }
      }
      
      private function tickItemGotoPickUp(param1:int) : void
      {
         var _loc2_:Boolean = false;
         if(this._curItemGoToPickUp)
         {
            _loc2_ = GeomUtil.getDistance(this._curItemGoToPickUp.x,this._curItemGoToPickUp.y,API.player.x,API.player.y) < 50;
            if(_loc2_)
            {
               this.pickDropItem(this._curItemGoToPickUp);
               this._curItemGoToPickUp = null;
            }
            if(!API.player.player_nowPathFinding)
            {
               this._curItemGoToPickUp = null;
            }
         }
      }
      
      public function getInventoryFull(param1:int) : void
      {
         if(this._hasPickUpDic[param1])
         {
            delete this._hasPickUpDic[param1];
         }
         API.ui.content.alertInventoryFull();
      }
      
      private function canItemPickup(param1:DropItemSprite, param2:Boolean = true) : Boolean
      {
         var _loc3_:Boolean = !API.player.isDie && !this._hasPickUpDic[param1.itemObjId] && (param1.ownerCharId == 0 || param1.ownerCharId == DataCenter.getInstance().stats.id || DataCenter.getInstance().isInTroop(param1.ownerCharId)) && param1.canPickUp;
         if(param2)
         {
            return _loc3_ && this.pickitemTimeLimit <= 0;
         }
         return _loc3_;
      }
      
      private function __confirm(param1:int) : void
      {
         API.gameKey.setKeyControl(-1,0);
         if(param1 == 1)
         {
            API.player.stopDoubleHeal();
            this.gotoPickUpItem(this._curItemGoToPickUp);
         }
      }
      
      public function addDropItem(param1:ItemDropInfo) : void
      {
         var _loc2_:DropItemSprite = null;
         if(!this._dropItems[param1.itemObjId])
         {
            if(param1.itemId == 16000056 && !API.map.nowInMuVsXiao)
            {
               return;
            }
            _loc2_ = new DropItemSprite(param1);
            this._dropItems[param1.itemObjId] = _loc2_;
            ALayerManager.getInstance().addChild(ALayerManager.getInstance().getALayer(_loc2_.footholdIndex),_loc2_);
            if(param1.dropMod == ItemDropInfo.DROP_MOD_DISAPPEAR)
            {
               _loc2_.dispairDirectly = true;
            }
            else if(param1.dropMod == ItemDropInfo.DROP_MOD_INITIAL_SPAWN)
            {
               _loc2_.noAirCartool = true;
            }
            if(!param1.isMeso && ItemType.isItemAShenQi(param1.itemId))
            {
               API.ui.content.noticePnl.addNotice(CN.replaceString(LangUtil.get("DROPITEMHANDLER_NOTICE_1"),StringTool.getItemString(param1.itemId),API.characterHandler.getPostionStrFromPos(_loc2_.x,_loc2_.y)));
            }
            if(param1.equipAptitude == EquipAptitudeType.PURPLE)
            {
               API.ui.content.noticePnl.addNotice(CN.replaceString(LangUtil.get("DROPITEMHANDLER_NOTICE_2"),StringTool.getItemString(param1.itemId),API.characterHandler.getPostionStrFromPos(_loc2_.x,_loc2_.y)));
            }
         }
      }
      
      public function getPickableDropItemsInRect(param1:Rectangle) : Array
      {
         var _loc3_:DropItemSprite = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in this._dropItems)
         {
            if(param1.contains(_loc3_.x,_loc3_.y) && this.canItemPickup(_loc3_) && !_loc3_.touchUp)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public function pickDropItem(param1:DropItemSprite, param2:Boolean = true) : void
      {
         if(this.canItemPickup(param1,param2))
         {
            if(param2)
            {
               this.pickitemTimeLimit = this.PICK_ITEM_TIME_LIMIT;
            }
            this._hasPickUpDic[param1.itemObjId] = LOCK_PICK_UP;
            if(param1.isShenQiKufu)
            {
               this.startCaptureSwordNow(param1);
            }
            else if(param1.itemid / 1000 != 15037)
            {
               Client.getInstance().requestItemPickup(param1.itemObjId);
            }
         }
         else if((this.pickitemTimeLimit <= 0 && param2 || !param2) && param1.canPickUp && !this._hasPickUpDic[param1.itemObjId] && param1.ownerCharId != 0 && !DataCenter.getInstance().isInTroop(param1.ownerCharId) && param1.ownerCharId != DataCenter.getInstance().stats.id)
         {
            API.ui.addNotice(LangUtil.get("DROPITEMHANDLER_NOTICE_4"));
         }
      }
      
      public function stopCaptureSword() : void
      {
         if(!this.nowCapturingSword)
         {
            return;
         }
         if(this._hasPickUpDic[this.captureTarget.itemObjId])
         {
            delete this._hasPickUpDic[this.captureTarget.itemObjId];
         }
         this.captureTarget = null;
         this.timeLeftCaptureSword = 0;
         if(this.captureLoading)
         {
            API.stage.removeChild(this.captureLoading);
            this.captureLoading = null;
         }
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:DropItemSprite = null;
         for(_loc1_ in this._dropItems)
         {
            this.removeItem(_loc1_);
         }
         for(_loc2_ in this._dropItemsPickUp)
         {
            _loc3_ = this._dropItemsPickUp[_loc2_];
            delete this._dropItemsPickUp[_loc2_];
            ALayerManager.getInstance().removeChild(_loc3_);
            if(_loc3_ == API.world.globalOverTarget)
            {
               _loc3_.handleOutMe();
            }
         }
         this._curItemGoToPickUp = null;
         this.stopCaptureSword();
      }
      
      public function onRoadGoToPickUp() : Boolean
      {
         return this._curItemGoToPickUp != null;
      }
   }
}


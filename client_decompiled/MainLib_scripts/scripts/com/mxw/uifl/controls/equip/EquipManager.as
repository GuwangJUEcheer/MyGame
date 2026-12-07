package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.GeneralInternalLoading;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.item.IItem;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.uiManage.CueManage;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class EquipManager
   {
      
      public static const EQUIP_PROP_LIMIT_LEVEL:int = 60;
      
      public static const EQUIP_STRENGTH_MAX_LEVEL:int = 10;
      
      private var _timer:Timer;
      
      private var _startTime:Number = 0;
      
      private var _loadingBar:GeneralInternalLoading;
      
      private var _finishedFun:Function;
      
      public var enableMergeStone:Boolean;
      
      private var _totalTime:Number = 0;
      
      private var _loading:Boolean = false;
      
      public function EquipManager()
      {
         super();
      }
      
      public static function getInstance() : EquipManager
      {
         return InstanceManager.createSingletonInstance(EquipManager);
      }
      
      public function positionLoadingBar() : void
      {
         if(this._loadingBar)
         {
            this._loadingBar.x = Config.STAGE_WIDTH / 2;
            this._loadingBar.y = Config.STAGE_HEIGHT / 2;
         }
      }
      
      public function onStoneMergeResponse(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int) : void
      {
         var _loc10_:* = undefined;
         if(ItemFactory.isItemAGouYu(param5))
         {
            _loc10_ = API.ui.content.windowMap[UIConfig.YU_LIAN_JIN_JIW_WINDOW];
            if(_loc10_)
            {
               _loc10_.operationResultHandler(param1,param2,param3,param4,param5,param6,param7,param8,param9);
            }
         }
         else if(API.ui.content.stoneWindow)
         {
            API.ui.content.stoneWindow.operationResultHandler(param1,param2,param3,param4,param5,param6,param7,param8,param9);
         }
      }
      
      private function clickGridHandler(param1:CueEvent) : void
      {
         this.showItemCrashDilog(param1.data as Array);
      }
      
      public function sureToBuyCrashItem(param1:Array) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this.getEquipXiuFuCfg().needItemId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         var _loc2_:Number = getTimer();
         var _loc3_:Number = _loc2_ - this._startTime;
         var _loc4_:Number = 100 * _loc3_ / this._totalTime;
         this._loadingBar.percent = Math.min(100,_loc4_);
         if(_loc4_ >= 100)
         {
            this.hideLoading();
            if(this._finishedFun != null)
            {
               this._finishedFun();
            }
         }
      }
      
      private function showItemCrashDilog(param1:Array) : void
      {
         var _loc2_:Object = this.getEquipXiuFuCfg();
         var _loc3_:String = "";
         var _loc4_:int = param1 ? int(param1.length) : 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc3_ += "【" + StringTool.getItemString(param1[_loc5_]) + "】";
            _loc5_++;
         }
         _loc3_ = CN.replaceString(CN.EQUIP_ITEM_CRASH_PROMPT,_loc3_,StringTool.getItemString(_loc2_.needItemId));
         MDialog.showEquipDialog(_loc3_,param1,this.sureToBuyCrashItem,false);
      }
      
      public function petDataChanged() : void
      {
         CallaterManager.callater(this.petDataChangedNow);
      }
      
      public function tiShengPetQianLi(param1:*) : void
      {
         var _loc2_:CocoPet = PetDataManage.getInstance().getAttachPet();
         if(_loc2_)
         {
            if(PetAddValue.getPetJieValue(_loc2_.itemId) < PetQianLiTiShengWindow.REQUEST_STAGE)
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("PETQIANLITISHENGWINDOW_NOENOUGH_STAGE"),PetQianLiTiShengWindow.REQUEST_STAGE + ""));
               return;
            }
            API.ui.content.showPetQianLiTiShengWindow(param1);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("PETQIANLITISHENGWINDOW_NO_ATTACH_PET"));
         }
      }
      
      private function petDataChangedNow() : void
      {
         var _loc1_:* = API.ui.content.windowMap[UIConfig.PET_QIANLI_TISHENG_WINDOW];
         if(_loc1_)
         {
            _loc1_.petDataChanged();
         }
      }
      
      public function showLoadingBar(param1:String, param2:Function, param3:Number = 500) : void
      {
         if(this._loading)
         {
            return;
         }
         if(!this._loadingBar)
         {
            this._loadingBar = new GeneralInternalLoading();
         }
         this._loadingBar.text = param1;
         this._loadingBar.percent = 0;
         this._startTime = getTimer();
         this._totalTime = param3;
         this._finishedFun = param2;
         this.positionLoadingBar();
         API.ui.content.addChild(this._loadingBar);
         if(!this._timer)
         {
            this._timer = new Timer(50);
         }
         this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler);
         this._timer.reset();
         this._timer.start();
         this._loading = true;
      }
      
      public function onBuffHeCheng_updateStatus(param1:Object) : void
      {
         var _loc2_:* = API.ui.content.windowMap[UIConfig.LIAO_LI_MADE_WINDOW];
         if(_loc2_)
         {
            _loc2_.onBuffHeCheng_updateStatus(param1);
         }
      }
      
      public function hideLoading() : void
      {
         if(this._timer)
         {
            this._timer.removeEventListener(TimerEvent.TIMER,this.timerHandler);
            this._timer.stop();
         }
         if(Boolean(this._loadingBar) && Boolean(this._loadingBar.parent))
         {
            this._loadingBar.parent.removeChild(this._loadingBar);
         }
         this._loading = false;
      }
      
      public function onHuodong_activeList(param1:Array) : void
      {
         var _loc3_:* = undefined;
         if(API.ui.content.stoneWindow)
         {
            _loc3_ = API.ui.content.stoneWindow.stoneCompositeWIndow;
            _loc3_.onHuodong_activeList(param1);
         }
         var _loc2_:* = API.ui.content.equipStrengthWindow;
         if(_loc2_)
         {
            _loc2_.onHuodong_activeList(param1);
         }
      }
      
      private function isACanDaZaoEquip(param1:IItem) : Boolean
      {
         if(ItemType.isItemADaZaoZhuangBei(param1.itemId))
         {
            if(!ItemType.isItemAShiZhuang(param1.itemId) && !ItemFactory.isItemAYuLian(param1.itemId) && !ItemFactory.isItemAHuiZhang(param1.itemId))
            {
               return true;
            }
         }
         return false;
      }
      
      private function isPetTransformCard(param1:IItem) : Boolean
      {
         return EquipmentPosition.getItemEquipPosition(param1.itemId) == EquipmentPosition.PetE;
      }
      
      private function isRoleTransformCard(param1:IItem) : Boolean
      {
         return EquipmentPosition.getItemEquipPosition(param1.itemId) == EquipmentPosition.EquipSZ;
      }
      
      private function isStrengthListEquip(param1:IItem) : Boolean
      {
         var _loc2_:EqpData = null;
         if(!param1)
         {
            return false;
         }
         try
         {
            _loc2_ = ItemFactory.IItem2ItemData(param1) as EqpData;
         }
         catch(error:Error)
         {
            return false;
         }
         if(!_loc2_)
         {
            return false;
         }
         if(ItemType.isItemAShiZhuang(param1.itemId) || ItemFactory.isItemAYuLian(param1.itemId) || ItemFactory.isItemAHuiZhang(param1.itemId) || ItemType.isItemAPetZhuangBei(param1.itemId))
         {
            return false;
         }
         try
         {
            return !this.isRoleTransformCard(param1) && !this.isPetTransformCard(param1);
         }
         catch(error:Error)
         {
         }
         return false;
      }
      
      private function isSpecialAttrListEquip(param1:IItem) : Boolean
      {
         if(this.isRoleTransformCard(param1))
         {
            return true;
         }
         if(this.isPetTransformCard(param1))
         {
            return true;
         }
         if(!this.isACanDaZaoEquip(param1))
         {
            return false;
         }
         return true;
      }
      
      private function isMythForgeListEquip(param1:IItem) : Boolean
      {
         if(!this.isStrengthListEquip(param1))
         {
            return false;
         }
         if(!(param1 is CocoEquip))
         {
            return false;
         }
         if(CocoEquip(param1).mythForgeCount > 0 || CocoEquip(param1).mythSkillId > 0 || CocoEquip(param1).mythWuxing > 0 || Boolean(CocoEquip(param1).mythAttrList) && CocoEquip(param1).mythAttrList.length > 0)
         {
            return false;
         }
         return true;
      }
      
      public function getStrengthEquipItems() : Array
      {
         var _loc6_:IItem = null;
         var _loc1_:Array = [];
         var _loc2_:* = API.dataCenter.commonItems;
         var _loc3_:* = API.dataCenter.equippedItems;
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            try
            {
               _loc6_ = _loc3_[_loc5_] as IItem;
               if(this.isStrengthListEquip(_loc6_) && !ItemType.isItemAPetZhuangBei(_loc6_.itemId))
               {
                  _loc6_.putOn = true;
                  _loc1_.push(_loc6_);
               }
            }
            catch(error:Error)
            {
            }
            _loc5_++;
         }
         _loc4_ = int(_loc2_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            try
            {
               _loc6_ = _loc2_[_loc5_] as IItem;
               if(this.isStrengthListEquip(_loc6_))
               {
                  _loc6_.putOn = false;
                  _loc1_.push(_loc6_);
               }
            }
            catch(error:Error)
            {
            }
            _loc5_++;
         }
         return _loc1_;
      }
      
      public function getSpecialAttrItems() : Array
      {
         var _loc6_:IItem = null;
         var _loc1_:Array = [];
         var _loc2_:Array = API.dataCenter.commonItems;
         var _loc3_:Array = API.dataCenter.equippedItems;
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_];
            if(this.isSpecialAttrListEquip(_loc6_) && !ItemType.isItemAPetZhuangBei(_loc6_.itemId))
            {
               _loc6_.putOn = true;
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         _loc4_ = int(_loc2_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc2_[_loc5_];
            if(this.isSpecialAttrListEquip(_loc6_))
            {
               _loc6_.putOn = false;
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         return _loc1_;
      }
      
      public function getMythForgeItems() : Array
      {
         var _loc6_:IItem = null;
         var _loc1_:Array = [];
         var _loc2_:Array = API.dataCenter.commonItems;
         var _loc3_:Array = API.dataCenter.equippedItems;
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_];
            if(this.isMythForgeListEquip(_loc6_) && !ItemType.isItemAPetZhuangBei(_loc6_.itemId))
            {
               _loc6_.putOn = true;
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         _loc4_ = int(_loc2_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc2_[_loc5_];
            if(this.isMythForgeListEquip(_loc6_))
            {
               _loc6_.putOn = false;
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         return _loc1_;
      }
      
      public function getTransformCardItems() : Array
      {
         var _loc6_:IItem = null;
         var _loc1_:Array = [];
         var _loc2_:Array = API.dataCenter.commonItems;
         var _loc3_:Array = API.dataCenter.equippedItems;
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc3_[_loc5_];
            if(this.isRoleTransformCard(_loc6_))
            {
               _loc6_.putOn = true;
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         _loc4_ = int(_loc2_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = _loc2_[_loc5_];
            if(this.isRoleTransformCard(_loc6_))
            {
               _loc6_.putOn = false;
               _loc1_.push(_loc6_);
            }
            _loc5_++;
         }
         return _loc1_;
      }
      
      public function getEquipItems() : Array
      {
         return this.getStrengthEquipItems();
      }
      
      public function onEquipWashPlusValueResponse(param1:int, param2:int, param3:Array) : void
      {
         var _loc15_:EquipStrengthWindow = null;
         var _loc4_:EqpData = null;
         var _loc5_:* = false;
         var _loc6_:* = undefined;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:Object = null;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:Object = null;
         var _loc14_:String = null;
         _loc15_ = API.ui.content.equipStrengthWindow as EquipStrengthWindow;
         if(!_loc15_)
         {
            _loc15_ = API.ui.content.windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
         }
         if(_loc15_ && _loc15_.specialAttrPanel && _loc15_.specialAttrPanel.parent)
         {
            if(param2 == 1)
            {
               _loc15_.specialAttrPanel.showPreviewResult(param1,param3,param3 ? param3.length : 0,0,0);
            }
            else
            {
               API.ui.addNotice("特性属性洗练失败");
            }
            return;
         }
         if(param2 == 1)
         {
            _loc4_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(param1,0)) as EqpData;
            _loc5_ = false;
            if(_loc4_.plusAttrList)
            {
               _loc5_ = _loc4_.plusAttrList.length == param3.length;
            }
            _loc6_ = API.ui.content.windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
            if(_loc6_)
            {
               _loc6_.operationResultHandler(_loc4_,param3);
            }
            if(_loc5_)
            {
               API.ui.addNotice(LangUtil.get("EQUIPLIANZHIWINDOW_WASH_PROP_SUCCESS_PROMPT"));
            }
            else
            {
               _loc7_ = _loc4_.plusAttrList ? int(_loc4_.plusAttrList.length) : 0;
               _loc8_ = [].concat(param3);
               _loc9_ = 0;
               while(_loc9_ < _loc7_)
               {
                  _loc10_ = _loc4_.plusAttrList[_loc9_];
                  _loc11_ = int(_loc8_.length);
                  _loc12_ = 0;
                  while(_loc12_ < _loc11_)
                  {
                     _loc13_ = _loc8_[_loc12_];
                     if(_loc10_.subAttrType == _loc13_.subAttrType && _loc10_.subArrtValue == _loc13_.subArrtValue)
                     {
                        _loc8_.splice(_loc12_,1);
                        break;
                     }
                     _loc12_++;
                  }
                  _loc9_++;
               }
               if(_loc8_.length > 0)
               {
                  _loc14_ = ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(_loc8_[0].subAttrType)] + "+" + _loc8_[0].subArrtValue;
                  API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIPLIANZHIWINDOW_ADD_PROP_SUCCESS_PROMPT"),_loc14_));
               }
            }
         }
         else
         {
            API.ui.addNotice(LangUtil.get("EQUIPLIANZHIWINDOW_RESR_PROP_FAIL_PROMPT"));
         }
      }
      
      public function onEquipWashSpecialAttrResponse(param1:int, param2:int, param3:Array, param4:int, param5:int, param6:int) : void
      {
         var _loc7_:EquipStrengthWindow = API.ui.content.equipStrengthWindow as EquipStrengthWindow;
         if(!_loc7_)
         {
            _loc7_ = API.ui.content.windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
         }
         if(_loc7_ && _loc7_.specialAttrPanel && _loc7_.specialAttrPanel.parent)
         {
            if(param2 == 1)
            {
               _loc7_.specialAttrPanel.showPreviewResult(param1,param3,param4,param5,param6);
            }
         }
      }
      
      public function onEquipWashMythAttrResponse(param1:int, param2:int, param3:Array, param4:int = 0, param5:int = 0, param6:int = 0, param7:int = 0, param8:int = 0) : void
      {
         var _loc9_:EquipStrengthWindow = API.ui.content.equipStrengthWindow as EquipStrengthWindow;
         if(!_loc9_)
         {
            _loc9_ = API.ui.content.windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
         }
         if(_loc9_ && _loc9_.mythAttrPanel && _loc9_.mythAttrPanel.parent)
         {
            if(param2 == 1)
            {
               _loc9_.mythAttrPanel.updateView();
            }
         }
      }
      
      public function onForgeStrength(param1:int) : void
      {
         var _loc2_:EquipStrengthWindow = API.ui.content.windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
         if(_loc2_)
         {
            _loc2_.operationResultHandler(1,param1);
         }
      }
      
      public function getEquipXiuFuCfg() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         return ObjectAccessor.getFromObject(_loc1_,["crash"]);
      }
      
      public function getStrengthTianShengPropCfg(param1:int, param2:int) : Object
      {
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc3_,["born"]);
         if(_loc4_)
         {
            _loc5_ = new Object();
            _loc5_.needItemId = _loc4_.needItemId;
            _loc5_.needMoney = _loc4_.needMoney["stage" + param2];
            _loc6_ = EquipmentPosition.getAttriNameFromPos(param1);
            _loc5_.needItemCnt = _loc4_[_loc6_].needItemCnt;
            _loc5_.prob = _loc4_[_loc6_].prob;
            return _loc5_;
         }
         return null;
      }
      
      public function onForgeAdditive(param1:int) : void
      {
         var _loc2_:EquipStrengthWindow = API.ui.content.windowMap[UIConfig.EQUIP_STRENGTH_WINDOW];
         if(_loc2_)
         {
            _loc2_.operationResultHandler(0,param1);
         }
      }
      
      public function onOpenPvp_equipCrash(param1:Array) : void
      {
         var _loc2_:CueGird = CueManage.getInstance().addMsg(CueGird.TYPE_ITEM_CRASH,param1);
         _loc2_.addEventListener(CueEvent.ITEM_CRASH,this.clickGridHandler);
      }
      
      public function onItemDataChanged() : void
      {
         CallaterManager.callater(this.onItemDataChangedNow);
      }
      
      public function onBuffHeCheng_showPanel(param1:Object) : void
      {
      }
      
      public function get loading() : Boolean
      {
         return this._loading;
      }
      
      private function onItemDataChangedNow() : void
      {
         EventManager.dispatchEvent(new Event(EventManager.ITEM_DATAS_CHANGED));
      }
   }
}


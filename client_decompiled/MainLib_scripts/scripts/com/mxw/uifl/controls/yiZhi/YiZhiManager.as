package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.CocoSpirit;
   import com.mxw.data.spirit.SpiritColor;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class YiZhiManager
   {
      
      public static const PACK_MAX_COUNT:int = 30;
      
      public static const MAX_YIZHI_LEVEL:int = 20;
      
      public static const EQUIP_MAX_COUNT:int = 8;
      
      public static var LIMIT_LEVEL:int = 20;
      
      private static const AUTO_UPGRADE_INTERVAL:int = 500;
      
      private static const AUTO_UPGRADE_TEACHER:int = 4;
      
      private static const AUTO_UPGRADE_MAX_IDLE_CYCLES:int = 8;
      
      private static const AUTO_UPGRADE_MAX_WAIT_TICKS:int = 8;
      
      private static const AUTO_UPGRADE_PANEL_TARGET:int = 10;
      
      public var freeCount:int;
      
      public var zhaoHuanCnt:int = 0;
      
      public var packLimit:int = 30;
      
      public var yiZhiEquipDatas:Array;
      
      public var yiZhiPackDatas:Array;
      
      public var yiZhiUpgradeData:CocoSpirit;
      
      private var _yueLi:Number = 0;
      
      public var yiZhiLi:Number = 0;
      
      public var equipLimit:int = 1;
      
      public var zhaoHuanTotal:int = 20;
      
      public var isPrompt:Boolean = true;
      
      public var carrayInfo:Array;
      
      private var _autoUpgradeTimer:Timer;
      
      private var _autoUpgradeTargetSlot:int = 0;
      
      private var _autoUpgradeRunning:Boolean = false;
      
      private var _autoWaitingResponse:Boolean = false;
      
      private var _autoUpgradeState:int = 0;
      
      private var _autoUpgradeNoProgressCount:int = 0;
      
      private var _autoWaitingTicks:int = 0;
      
      private var _autoUpgradePanelCount:int = 0;
      
      public function YiZhiManager()
      {
         super();
         this.carrayInfo = [];
         this.yiZhiEquipDatas = [];
         this.yiZhiPackDatas = [];
         this.yiZhiUpgradeData = null;
         this.setCarrayInfo();
      }
      
      public static function getInstance() : YiZhiManager
      {
         return InstanceManager.createSingletonInstance(YiZhiManager);
      }
      
      public function requestYiZhi(param1:int, param2:int) : void
      {
         if(this.freeCount < 1 && this.yueLi < param2)
         {
            API.ui.addNotice(LangUtil.get("YIZHI_NO_ENOUGH_YUELI_TIP"));
            return;
         }
         API.client.requestSpirit_gainFromNpc(param1);
      }
      
      public function onSpirit_pickedList(param1:Array) : void
      {
         if(this.yiZhiStudyWindow)
         {
            this.yiZhiStudyWindow.playPickYiZhiEffect(param1);
         }
         if(this._autoUpgradeRunning && this._autoUpgradeState == 4 && this._autoWaitingResponse)
         {
            this._autoWaitingResponse = false;
            this._autoUpgradeState = 5;
            this.scheduleNextAutoUpgradeTick();
         }
      }
      
      public function onSpirit_panelItems(param1:Array) : void
      {
         if(this.yiZhiStudyWindow)
         {
            this.yiZhiStudyWindow.setYiZhiData(param1);
         }
         if(this._autoUpgradeRunning && this._autoUpgradeState == 2 && this._autoWaitingResponse)
         {
            var _loc2_:int = param1 ? int(param1.length) : 0;
            this._autoWaitingResponse = false;
            if(_loc2_ <= this._autoUpgradePanelCount)
            {
               ++this._autoUpgradeNoProgressCount;
               if(this._autoUpgradeNoProgressCount >= AUTO_UPGRADE_MAX_IDLE_CYCLES)
               {
                  API.ui.addNotice("意志商店暂无可学习的意志，自动升级已停止");
                  this.stopAutoUpgrade();
                  return;
               }
            }
            else
            {
               this._autoUpgradeNoProgressCount = 0;
            }
            this._autoUpgradePanelCount = _loc2_;
            this._autoUpgradeState = _loc2_ >= AUTO_UPGRADE_PANEL_TARGET ? 3 : 1;
            this.scheduleNextAutoUpgradeTick();
         }
      }
      
      public function set yueLi(param1:Number) : void
      {
         this._yueLi = param1;
         if(this.yiZhiStudyWindow)
         {
            this.yiZhiStudyWindow.updateYueLiAndYuanBao();
         }
      }
      
      public function onSpirit_npcStatus(param1:Array, param2:int, param3:Boolean, param4:int) : void
      {
         this.freeCount = param2;
         this.zhaoHuanCnt = param4;
         if(this.yiZhiStudyWindow)
         {
            this.yiZhiStudyWindow.updateNpcStatus(param1,param2,param3);
         }
      }
      
      public function caculateYiZhiLi(param1:Array) : int
      {
         var _loc5_:YiZhiData = null;
         var _loc2_:int = param1 ? int(param1.length) : 0;
         var _loc3_:Number = 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = new YiZhiData(param1[_loc4_]);
            _loc3_ += _loc5_.rongHeExp;
            _loc4_++;
         }
         return _loc3_ / 30;
      }
      
      public function get yiZhiPackWindow() : YiZhiPackWindow
      {
         return API.ui.content.windowMap[UIConfig.YI_ZHI_PACK_WINDOW];
      }
      
      public function get yiZhiStudyWindow() : YiZhiStudyWindow
      {
         return API.ui.content.windowMap[UIConfig.YI_ZHI_STUDY_WINDOW];
      }
      
      public function cancelToRongHe(param1:Object) : void
      {
      }
      
      public function onSpirit_updateSpiritInventory(param1:Boolean, param2:Array) : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:CocoSpirit = null;
         if(param1)
         {
            this.yiZhiPackDatas = [];
            this.yiZhiUpgradeData = null;
            _loc3_ = param2 ? param2 : [];
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               _loc5_ = _loc3_[_loc4_];
               if(_loc5_.slot == 0)
               {
                  this.yiZhiUpgradeData = _loc5_;
               }
               else if(_loc5_.slot > 0)
               {
                  this.yiZhiPackDatas.push(_loc5_);
               }
               _loc4_++;
            }
         }
         else
         {
            this.yiZhiEquipDatas = [];
            _loc3_ = param2 ? param2 : [];
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               _loc5_ = _loc3_[_loc4_];
               if(_loc5_.slot < 0)
               {
                  this.yiZhiEquipDatas.push(_loc5_);
               }
               _loc4_++;
            }
         }
         this.scheduleRefreshPackUI();
      }
      
      public function zhaoHuanTeacher(param1:int, param2:int) : void
      {
         if(param2 > API.dataCenter.cashMoney)
         {
            API.ui.addNotice(LangUtil.get("YIZHI_NO_ENOUGH_YUANBAO_TIP"));
         }
         else
         {
            API.client.requestSpirit_lightSpecial(param1);
         }
      }
      
      public function onSpirit_addSpiritItem(param1:CocoSpirit) : void
      {
         this.addLocalSpirit(param1);
         this.scheduleRefreshPackUI();
         if(this._autoUpgradeRunning)
         {
            this._autoUpgradeNoProgressCount = 0;
            if(this._autoUpgradeState == 4 && this._autoWaitingResponse)
            {
               this._autoWaitingResponse = false;
               this._autoUpgradeState = 5;
               this.scheduleNextAutoUpgradeTick();
            }
         }
      }
      
      public function showYiZhiPackWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.YI_ZHI_PACK_WINDOW);
      }
      
      private function updateYiZhiLi() : void
      {
         this.yiZhiLi = this.caculateYiZhiLi(this.yiZhiEquipDatas);
         if(this.yiZhiPackWindow)
         {
            this.yiZhiPackWindow.updateYiZhiLi(this.yiZhiLi);
         }
         API.ui.content.charWindow.setYiZhiData(this.yiZhiLi,this.getYiZhiPropToopTioInfo(this.yiZhiEquipDatas,this.yiZhiLi));
      }
      
      private function scheduleRefreshPackUI() : void
      {
         CallaterManager.callater(this.refreshPackUINow);
      }
      
      private function refreshPackUINow() : void
      {
         this.syncPackWindow();
         this.updateYiZhiLi();
      }
      
      private function getYizhiName(param1:String) : String
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:String = "<yizhi>";
         var _loc5_:String = "</yizhi>";
         var _loc6_:int = param1.search(_loc4_);
         var _loc7_:int = param1.search(_loc5_);
         if(_loc6_ == -1 || _loc7_ == -1)
         {
            return param1;
         }
         _loc2_ = int(param1.substring(_loc6_ + _loc4_.length,_loc7_));
         return this.getYiZhiNameById(_loc2_);
      }
      
      public function onSpirit_updateSpiritItem(param1:CocoSpirit) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1.slot == 0)
         {
            this.yiZhiUpgradeData = param1;
            this.scheduleRefreshPackUI();
            this.checkAutoUpgradeTargetMaxLevel(param1);
            return;
         }
         _loc2_ = param1.slot > 0 ? this.yiZhiPackDatas : this.yiZhiEquipDatas;
         _loc3_ = int(_loc2_.length);
         while(_loc4_ < _loc3_)
         {
            if(CocoSpirit(_loc2_[_loc4_]).slot == param1.slot)
            {
               _loc2_.splice(_loc4_,1,param1);
               break;
            }
            _loc4_++;
         }
         this.scheduleRefreshPackUI();
         this.checkAutoUpgradeTargetMaxLevel(param1);
      }
      
      public function sureToRongHe(param1:Object) : void
      {
         API.client.requestSpirit_oneEatOne(param1.slot1,param1.slot2);
      }
      
      public function get yueLi() : Number
      {
         return this._yueLi;
      }
      
      public function onSpirit_updateInventoryLimit(param1:int, param2:int) : void
      {
         this.packLimit = param1;
         this.equipLimit = param2;
         if(this.yiZhiPackWindow)
         {
            this.yiZhiPackWindow.updateEquipLimit(param2);
            this.yiZhiPackWindow.updatePackLimit(param1);
         }
      }
      
      public function onSpirit_moveSpiritItem(param1:int, param2:int) : void
      {
         var _loc3_:CocoSpirit = this.removeLocalSpiritBySlot(param1);
         var _loc4_:CocoSpirit = this.removeLocalSpiritBySlot(param2);
         if(_loc3_)
         {
            _loc3_.slot = param2;
            this.addLocalSpirit(_loc3_);
         }
         if(_loc4_)
         {
            _loc4_.slot = param1;
            this.addLocalSpirit(_loc4_);
         }
         this.scheduleRefreshPackUI();
      }
      
      public function showYiZhiStudyWindow() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.setDOShow(UIConfig.YI_ZHI_STUDY_WINDOW,true);
         if(this.yiZhiStudyWindow)
         {
            API.client.requestSpirit_openPanel();
         }
      }
      
      public function getYiZhiPropToopTioInfo(param1:Array, param2:int) : String
      {
         var _loc6_:YiZhiData = null;
         var _loc3_:String = LangUtil.get("YIZHI_YIZHILI_LABEL") + param2;
         var _loc4_:int = param1 ? int(param1.length) : 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = new YiZhiData(param1[_loc5_]);
            _loc3_ += "<br><font color=\'#" + _loc6_.textColor.toString(16) + "\'>" + _loc6_.name + " Lv." + _loc6_.level + "</font> <font color=\'#ff9100\'>" + _loc6_.desc + "</font>";
            _loc5_++;
         }
         return _loc3_;
      }
      
      public function getTeacherData() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Spirit,"common");
         return ObjectAccessor.getFromObject(_loc1_,["gain"]);
      }
      
      public function onSpirit_removeSpiritItem(param1:int) : void
      {
         this.removeLocalSpiritBySlot(param1);
         this.scheduleRefreshPackUI();
         if(this._autoUpgradeRunning && this._autoUpgradeState == 6 && this._autoWaitingResponse)
         {
            this._autoWaitingResponse = false;
            this._autoUpgradeState = 5;
            this.scheduleNextAutoUpgradeTick();
         }
      }
      
      public function rongHeYiZhi(param1:YiZhiData, param2:YiZhiData) : void
      {
         var _loc3_:YiZhiData = null;
         var _loc4_:YiZhiData = null;
         var _loc9_:int = 0;
         if(param2.color == SpiritColor.YELLOW && param1.color == SpiritColor.YELLOW)
         {
            FamillyPopUpWindow.popUpWindow(LangUtil.get("YIZHI_YELLOW_NOT_RONGHE"),{
               "slot1":param1,
               "slot2":param2
            },this.cancelToRongHe,"",this.cancelToRongHe);
            return;
         }
         if(param2.level == MAX_YIZHI_LEVEL && param1.level == MAX_YIZHI_LEVEL || param2.level == MAX_YIZHI_LEVEL && param1.color == SpiritColor.YELLOW || param1.level == MAX_YIZHI_LEVEL && param2.color == SpiritColor.YELLOW)
         {
            FamillyPopUpWindow.popUpWindow(CN.replaceString(LangUtil.get("YIZHI_MAX_LEVEL_NOT_RONGHE"),MAX_YIZHI_LEVEL),{
               "slot1":param1,
               "slot2":param2
            },this.cancelToRongHe,"",this.cancelToRongHe);
            return;
         }
         if(param2.color == SpiritColor.YELLOW)
         {
            _loc3_ = param1;
            _loc4_ = param2;
         }
         else if(param1.color == SpiritColor.YELLOW)
         {
            _loc3_ = param2;
            _loc4_ = param1;
         }
         else if(param2.color > param1.color)
         {
            _loc3_ = param2;
            _loc4_ = param1;
         }
         else if(param2.color == param1.color)
         {
            if(param2.level >= param1.level)
            {
               _loc3_ = param2;
               _loc4_ = param1;
            }
            else
            {
               _loc3_ = param1;
               _loc4_ = param2;
            }
         }
         else
         {
            _loc3_ = param1;
            _loc4_ = param2;
         }
         if(_loc3_.level == MAX_YIZHI_LEVEL)
         {
            FamillyPopUpWindow.popUpWindow(CN.replaceString(LangUtil.get("YIZHI_MAX_LEVEL_NOT_RONGHE"),MAX_YIZHI_LEVEL),{
               "slot1":param1,
               "slot2":param2
            },this.cancelToRongHe,"",this.cancelToRongHe);
            return;
         }
         var _loc5_:int = _loc3_.exp + _loc4_.rongHeExp;
         var _loc6_:Object = ImgUtil.getImg(ImgType.Spirit,"common");
         _loc6_ = ObjectAccessor.getFromObject(_loc6_,"levelUp");
         var _loc7_:int = 0;
         if(_loc6_)
         {
            _loc9_ = YiZhiManager.MAX_YIZHI_LEVEL;
            while(_loc9_ > _loc3_.level)
            {
               if(_loc5_ >= _loc6_["level" + _loc9_][_loc3_.colorType])
               {
                  _loc7_ = _loc9_;
                  break;
               }
               _loc9_--;
            }
         }
         var _loc8_:* = CN.replaceString(LangUtil.get("YIZHI_RONGHE_TIP"),_loc3_.hasColorName,_loc4_.hasColorName,_loc4_.rongHeExp);
         if(_loc7_ > _loc3_.level)
         {
            _loc8_ += CN.replaceString(LangUtil.get("YIZHI_RONGHE_TIP_1"),_loc7_);
         }
         _loc8_ = "<p align=\'center\'>" + _loc8_ + "</p>";
         FamillyPopUpWindow.popUpWindow(_loc8_,{
            "slot1":param2.slot,
            "slot2":param1.slot
         },this.sureToRongHe,"",this.cancelToRongHe);
      }
      
      public function getYiZhiNameById(param1:int) : String
      {
         var _loc2_:YiZhiData = YiZhiData.getYiZhiData(param1);
         return "<font color=\'#" + _loc2_.textColor.toString(16) + "\'><a href=\'event:\'>【" + _loc2_.name + "】</a></font>";
      }
      
      public function fitrateYIZHIString(param1:String) : String
      {
         var _loc2_:String = param1;
         var _loc3_:RegExp = /<yizhi>.*?<\/yizhi>/gim;
         var _loc4_:Array = _loc2_.match(_loc3_);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc2_.replace(_loc4_[_loc5_],this.getYizhiName(_loc4_[_loc5_]));
            _loc5_++;
         }
         return _loc2_;
      }
      
      private function setCarrayInfo() : void
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Spirit,"common");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,"carry");
         for(_loc2_ in _loc1_)
         {
            _loc3_ = int(_loc2_.substring(5,_loc2_.length));
            this.carrayInfo.push(_loc3_);
         }
         this.carrayInfo.sort(Array.NUMERIC);
         YiZhiManager.LIMIT_LEVEL = this.carrayInfo[0];
         API.ui.content.smallMapWindow.onLevelChanged();
         if(API.ui.content.bailianWindow)
         {
            API.ui.content.bailianWindow.updateYiZhiButtonVisible();
         }
      }
      
      public function startAutoUpgrade(param1:int) : void
      {
         this._autoUpgradeTargetSlot = param1;
         this._autoUpgradeRunning = true;
         this._autoWaitingResponse = false;
         this._autoUpgradeState = 0;
         this._autoUpgradeNoProgressCount = 0;
         this._autoWaitingTicks = 0;
         this._autoUpgradePanelCount = 0;
         if(!this._autoUpgradeTimer)
         {
            this._autoUpgradeTimer = new Timer(AUTO_UPGRADE_INTERVAL);
            this._autoUpgradeTimer.addEventListener(TimerEvent.TIMER,this.onAutoUpgradeTick);
         }
         this.scheduleNextAutoUpgradeTick();
         this.onAutoUpgradeTick(null);
      }
      
      public function stopAutoUpgrade() : void
      {
         this._autoUpgradeRunning = false;
         this._autoWaitingResponse = false;
         this._autoUpgradeState = 0;
         if(this._autoUpgradeTimer)
         {
            this._autoUpgradeTimer.stop();
         }
         if(this.yiZhiPackWindow)
         {
            this.yiZhiPackWindow.onAutoUpgradeStopped();
         }
      }
      
      public function get autoUpgradeRunning() : Boolean
      {
         return this._autoUpgradeRunning;
      }
      
      private function onAutoUpgradeTick(param1:TimerEvent) : void
      {
         if(!this._autoUpgradeRunning)
         {
            return;
         }
         if(this._autoWaitingResponse)
         {
            ++this._autoWaitingTicks;
            if(this._autoWaitingTicks >= AUTO_UPGRADE_MAX_WAIT_TICKS)
            {
               API.ui.addNotice("自动升级遇到异常，已停止");
               this.stopAutoUpgrade();
            }
            return;
         }
         switch(this._autoUpgradeState)
         {
            case 0:
               API.client.requestSpirit_openPanel();
               this._autoUpgradeState = 1;
               break;
            case 1:
               this._autoWaitingResponse = true;
               this._autoWaitingTicks = 0;
               API.client.requestSpirit_gainFromNpc(AUTO_UPGRADE_TEACHER);
               this._autoUpgradeState = 2;
               break;
            case 3:
               this._autoUpgradePanelCount = 0;
               this._autoWaitingResponse = true;
               this._autoWaitingTicks = 0;
               API.client.requestSpirit_pickUpAll();
               this._autoUpgradeState = 4;
               break;
            case 5:
               if(!this.findSpiritBySlot(this._autoUpgradeTargetSlot))
               {
                  API.ui.addNotice("锁定意志不存在，自动升级已停止");
                  this.stopAutoUpgrade();
                  break;
               }
               if(this.isTargetMaxLevel())
               {
                  API.ui.addNotice("意志已达满级，自动升级已停止");
                  this.stopAutoUpgrade();
                  break;
               }
               var bagSpirit:CocoSpirit = this.findFirstFeedableSpirit();
               if(bagSpirit)
               {
                  this._autoWaitingResponse = true;
                  this._autoWaitingTicks = 0;
                  API.client.requestSpirit_oneEatOne(this._autoUpgradeTargetSlot,bagSpirit.slot);
                  this._autoUpgradeState = 6;
                  break;
               }
               if(this.yiZhiPackDatas.length == 0)
               {
                  if(this._autoUpgradeNoProgressCount >= AUTO_UPGRADE_MAX_IDLE_CYCLES)
                  {
                     API.ui.addNotice("意志商店暂无可学习的意志，自动升级已停止");
                     this.stopAutoUpgrade();
                  }
                  else
                  {
                     ++this._autoUpgradeNoProgressCount;
                     this._autoUpgradePanelCount = 0;
                     this._autoUpgradeState = 1;
                  }
               }
               else
               {
                  API.ui.addNotice("背包中的意志无法再喂给当前锁定的意志，自动升级已停止");
                  this.stopAutoUpgrade();
               }
               break;
            case 2:
            case 4:
            case 6:
         }
      }
      
      private function scheduleNextAutoUpgradeTick() : void
      {
         if(!this._autoUpgradeRunning || !this._autoUpgradeTimer)
         {
            return;
         }
         this._autoUpgradeTimer.reset();
         this._autoUpgradeTimer.start();
      }
      
      private function findFirstFeedableSpirit() : CocoSpirit
      {
         var _loc2_:CocoSpirit = null;
         var _loc3_:YiZhiData = null;
         var _loc4_:CocoSpirit = null;
         var _loc5_:YiZhiData = null;
         var _loc1_:int = int(this.yiZhiPackDatas.length);
         var _loc6_:int = 0;
         _loc2_ = this.findSpiritBySlot(this._autoUpgradeTargetSlot);
         _loc3_ = _loc2_ ? new YiZhiData(_loc2_) : null;
         while(_loc6_ < _loc1_)
         {
            _loc4_ = this.yiZhiPackDatas[_loc6_];
            if(_loc4_.slot != this._autoUpgradeTargetSlot)
            {
               _loc5_ = new YiZhiData(_loc4_);
               if(!(_loc3_ && _loc3_.color == SpiritColor.YELLOW && _loc5_.color == SpiritColor.YELLOW))
               {
                  return _loc4_;
               }
            }
            _loc6_++;
         }
         return null;
      }
      
      private function isTargetMaxLevel() : Boolean
      {
         var _loc1_:CocoSpirit = this.findSpiritBySlot(this._autoUpgradeTargetSlot);
         return Boolean(_loc1_) ? _loc1_.level >= MAX_YIZHI_LEVEL : false;
      }
      
      private function checkAutoUpgradeTargetMaxLevel(param1:CocoSpirit) : void
      {
         if(this._autoUpgradeRunning && param1.slot == this._autoUpgradeTargetSlot && param1.level >= MAX_YIZHI_LEVEL)
         {
            API.ui.addNotice("意志已达满级，自动升级已停止");
            this.stopAutoUpgrade();
         }
      }
      
      private function syncPackWindow() : void
      {
         if(this.yiZhiPackWindow)
         {
            this.yiZhiPackWindow.setPackData(this.yiZhiPackDatas);
            this.yiZhiPackWindow.setEquipData(this.yiZhiEquipDatas);
            this.yiZhiPackWindow.setUpgradeData(this.yiZhiUpgradeData);
         }
      }
      
      private function addLocalSpirit(param1:CocoSpirit) : void
      {
         if(!param1)
         {
            return;
         }
         if(param1.slot > 0)
         {
            this.yiZhiPackDatas.push(param1);
         }
         else if(param1.slot < 0)
         {
            this.yiZhiEquipDatas.push(param1);
         }
         else
         {
            this.yiZhiUpgradeData = param1;
         }
      }
      
      private function removeLocalSpiritBySlot(param1:int) : CocoSpirit
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         if(param1 == 0)
         {
            var _loc4_:CocoSpirit = this.yiZhiUpgradeData;
            this.yiZhiUpgradeData = null;
            return _loc4_;
         }
         _loc3_ = param1 > 0 ? this.yiZhiPackDatas : this.yiZhiEquipDatas;
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            if(CocoSpirit(_loc3_[_loc2_]).slot == param1)
            {
               return _loc3_.splice(_loc2_,1)[0];
            }
            _loc2_++;
         }
         return null;
      }
      
      private function findSpiritBySlot(param1:int) : CocoSpirit
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         if(param1 == 0)
         {
            return this.yiZhiUpgradeData;
         }
         _loc3_ = param1 > 0 ? this.yiZhiPackDatas : this.yiZhiEquipDatas;
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            if(CocoSpirit(_loc3_[_loc2_]).slot == param1)
            {
               return _loc3_[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
   }
}


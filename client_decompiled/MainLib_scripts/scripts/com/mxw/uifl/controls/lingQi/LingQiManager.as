package com.mxw.uifl.controls.lingQi
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.data.item.LingQi;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   
   public class LingQiManager
   {
      
      public var _itemPos:int;
      
      public var zhiyeSkill:int;
      
      public var suiPianArr:Array;
      
      public var kaiGuangNeedInfo:KaiGuangInfo;
      
      public var lingHuaNeedInfo:LingHuaInfo;
      
      private var lingQiJieShao:String = "";
      
      public var plusAttr:int;
      
      public var xiLanNeedInfo:XiLianInfo;
      
      public var _itemId:int;
      
      private var etcReady:Boolean = false;
      
      private var showJieShao:Boolean;
      
      public var shiJieSkill:int;
      
      public function LingQiManager()
      {
         super();
      }
      
      public static function getInstance() : LingQiManager
      {
         return InstanceManager.createSingletonInstance(LingQiManager);
      }
      
      public function showLingQiJieShao() : void
      {
         this.showJieShao = true;
         if(this.lingQiJieShao.length <= 0)
         {
            this.loadCfg();
            return;
         }
         var _loc1_:FamillyPopUpWindow = FamillyPopUpWindow.popUpWindow(this.lingQiJieShao,null,this.hideJieShao,CN.DIALOG_BTN_STOP_DIALOG);
         _loc1_.windowWidth = 400;
         _loc1_.hideCancelButton();
      }
      
      private function hideJieShao(param1:Object) : void
      {
         this.showJieShao = false;
      }
      
      public function get lhWindow() : LingHuaWindow
      {
         if(API.ui.content.lingHuaWindow)
         {
            return API.ui.content.lingHuaWindow;
         }
         return null;
      }
      
      public function get xlWindow() : XiLianWindow
      {
         if(API.ui.content.xiLianWindow)
         {
            return API.ui.content.xiLianWindow;
         }
         return null;
      }
      
      private function updateInfo() : void
      {
         if(this.kgWindow)
         {
            this.kgWindow.showInfo();
         }
         if(this.lhWindow)
         {
            this.lhWindow.showInfo();
         }
         if(this.xlWindow)
         {
            this.xlWindow.showInfo();
         }
         if(this.showJieShao)
         {
            this.showLingQiJieShao();
         }
      }
      
      public function loadCfg() : void
      {
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:Array = null;
         var _loc9_:Array = null;
         var _loc10_:String = null;
         var _loc11_:Array = null;
         var _loc12_:String = null;
         var _loc13_:Object = null;
         var _loc14_:String = null;
         var _loc15_:Array = null;
         var _loc16_:uint = 0;
         if(this.etcReady)
         {
            return;
         }
         this.etcReady = false;
         this.kaiGuangNeedInfo = new KaiGuangInfo();
         this.lingHuaNeedInfo = new LingHuaInfo();
         this.xiLanNeedInfo = new XiLianInfo();
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"LingQi");
         for(_loc4_ in _loc1_)
         {
            if(_loc4_ == "LingQiJieShao")
            {
               this.lingQiJieShao = _loc1_[_loc4_];
               continue;
            }
            _loc7_ = ObjectAccessor.getFromObject(_loc1_,[_loc4_]);
            if(!_loc7_.hasOwnProperty("name"))
            {
               continue;
            }
            switch(_loc7_.name)
            {
               case "Debris":
                  this.suiPianArr = [];
                  for(_loc3_ in _loc7_)
                  {
                     if(_loc3_ != "name")
                     {
                        if(_loc3_ != "DebrisCnt")
                        {
                           this.suiPianArr.push(_loc7_[_loc3_]);
                        }
                     }
                  }
                  this.suiPianArr.sort(Array.NUMERIC);
                  break;
               case "kaiguang":
                  _loc8_ = String(_loc7_.needItemId).split(",");
                  _loc9_ = String(_loc7_.needItemCnt).split(",");
                  this.kaiGuangNeedInfo.kgChuiId = _loc8_[0];
                  this.kaiGuangNeedInfo.kgChuiCnt = _loc9_[0];
                  this.kaiGuangNeedInfo.kgShiId = _loc8_[1];
                  this.kaiGuangNeedInfo.kgShiCnt = _loc9_[1];
                  _loc2_ = _loc7_.attrs as Object;
                  for each(_loc3_ in _loc2_)
                  {
                     switch(_loc3_.type)
                     {
                        case "job_skill_level":
                           this.kaiGuangNeedInfo.jobSkillLevel = _loc3_.value;
                           break;
                        case "world_skill_level":
                           this.kaiGuangNeedInfo.worldSkillLevel = _loc3_.value;
                     }
                  }
                  break;
               case "linghua":
                  this.lingHuaNeedInfo.lhShiId = _loc7_.needItemid;
                  this.lingHuaNeedInfo.lhShiCnt = _loc7_.needItemCnt;
                  _loc2_ = _loc7_.attrs as Object;
                  for each(_loc3_ in _loc2_)
                  {
                     switch(_loc3_.type)
                     {
                        case "atk1":
                           this.lingHuaNeedInfo.atk1 = _loc3_.value;
                           break;
                        case "atk2":
                           this.lingHuaNeedInfo.atk2 = _loc3_.value;
                           break;
                        case "atk3":
                           this.lingHuaNeedInfo.atk3 = _loc3_.value;
                           break;
                        case "atk4":
                           this.lingHuaNeedInfo.atk4 = _loc3_.value;
                           break;
                        case "atk5":
                           this.lingHuaNeedInfo.atk5 = _loc3_.value;
                           break;
                        case "atk6":
                           this.lingHuaNeedInfo.atk6 = _loc3_.value;
                     }
                  }
                  break;
               case "xilian":
                  this.xiLanNeedInfo.xlShiId = _loc7_.needItemId;
                  this.xiLanNeedInfo.xlShiCnt = _loc7_.needItemCnt;
                  _loc2_ = _loc7_.attrs as Object;
                  for each(_loc3_ in _loc2_)
                  {
                     switch(_loc3_.type)
                     {
                        case "atk":
                           this.xiLanNeedInfo.xlAtk = _loc3_.value;
                     }
                  }
            }
         }
         _loc5_ = ImgUtil.getImg(ImgType.LingQi,"20100001");
         _loc6_ = ImgUtil.getImg(ImgType.LingQi,"20200001");
         if(Boolean(_loc5_) && Boolean(_loc6_))
         {
            _loc5_ = ObjectAccessor.getFromObject(_loc5_,["info"]);
            _loc10_ = _loc5_.baseAttr;
            _loc11_ = this.decodeString(_loc10_);
            _loc6_ = ObjectAccessor.getFromObject(_loc6_,["info"]);
            _loc12_ = _loc6_.baseAttr;
            _loc13_ = this.decodeString(_loc12_);
            this.kaiGuangNeedInfo.kgAtk = int(_loc13_[0].subArrtValue) - int(_loc11_[0].subArrtValue);
            this.kaiGuangNeedInfo.kgMxHp = int(_loc13_[1].subArrtValue) - int(_loc11_[1].subArrtValue);
            if(_loc6_.hasOwnProperty("specialAttr"))
            {
               _loc14_ = _loc6_.specialAttr;
               _loc15_ = this.decodeString(_loc14_);
               _loc16_ = 0;
               while(_loc16_ < _loc15_.length)
               {
                  switch(String(_loc15_[_loc16_].subAttrType))
                  {
                     case "JOB_SKILL_LEVEL":
                        this.zhiyeSkill = int(_loc15_[_loc16_].subArrtValue);
                        break;
                     case "WORLD_SKILL_LEVEL":
                        this.shiJieSkill = int(_loc15_[_loc16_].subArrtValue);
                        break;
                     case "ANTI_SEAL_PET":
                  }
                  _loc16_++;
               }
            }
         }
         this.etcReady = true;
         this.updateInfo();
      }
      
      public function onLingEquipLingHuaResult(param1:int, param2:Array) : void
      {
         var _loc3_:LingQi = null;
         var _loc4_:ItemData = null;
         if(param1 == 1)
         {
            this.plusAttr = 1;
            _loc3_ = API.dataCenter.getItemBySlotFromList(API.dataCenter.commonItems,this._itemPos) as LingQi;
            _loc4_ = ItemFactory.IItem2ItemData(_loc3_);
            _loc4_.position = this._itemPos;
            _loc4_.plusAttrList = param2;
            API.ui.content.itemFrame.setSingleData(_loc4_);
            _loc3_.plusAttrList = param2;
            API.dataCenter.updateCommonItems(_loc3_);
            this.updateInfo();
         }
      }
      
      public function updatePlusAttr(param1:Array) : void
      {
         this.plusAttr = param1[0].subArrtValue * 6;
      }
      
      private function decodeString(param1:String) : Array
      {
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc2_:Array = [];
         var _loc3_:Array = param1.split(";");
         var _loc4_:uint = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = String(_loc3_[_loc4_]).split(":");
            _loc6_ = {};
            _loc6_.subAttrType = _loc5_[0];
            _loc6_.subArrtValue = _loc5_[1];
            _loc2_.push(_loc6_);
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function onLingEquipKaiGuangResult(param1:int) : void
      {
      }
      
      public function onLingEquipWashUpResult(param1:int, param2:int, param3:Array) : void
      {
         var _loc4_:LingQi = null;
         var _loc5_:ItemData = null;
         if(param1 == 1)
         {
            this.updatePlusAttr(param3);
            _loc4_ = API.dataCenter.getItemBySlotFromList(API.dataCenter.commonItems,this._itemPos) as LingQi;
            _loc5_ = ItemFactory.IItem2ItemData(_loc4_);
            _loc5_.position = this._itemPos;
            _loc5_.plusAttrList = param3;
            API.ui.content.itemFrame.setSingleData(_loc5_);
            _loc4_.plusAttrList = param3;
            API.dataCenter.updateCommonItems(_loc4_);
            this.updateInfo();
         }
      }
      
      public function get kgWindow() : KaiGuangWindow
      {
         if(API.ui.content.kaiGuangWindow)
         {
            return API.ui.content.kaiGuangWindow;
         }
         return null;
      }
   }
}


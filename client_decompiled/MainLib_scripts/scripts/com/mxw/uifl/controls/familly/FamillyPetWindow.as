package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.FamillyPetItemSelectEvent;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class FamillyPetWindow extends UIWindow
   {
      
      private var _OKBtn:MButtonF;
      
      public var isManager:Boolean;
      
      private var _selectedItems:Array;
      
      private var _tipText:TextArea2;
      
      private var _listLabel:MGlowLabel;
      
      private var _setBossCnt:int;
      
      public var hasSetThisWeek:Boolean;
      
      private var _allItems:Array = [];
      
      public function FamillyPetWindow()
      {
         super(260,320,true);
      }
      
      public static function secondsToTime(param1:int) : String
      {
         return String(uint(param1 / 3600)) + ":" + String(uint(param1 / 60));
      }
      
      public static function timeToSeconds(param1:String) : int
      {
         var _loc2_:Array = param1.split(":");
         return int(_loc2_[0] * 3600 + _loc2_[1] * 60);
      }
      
      public function setData(param1:int, param2:int, param3:int, param4:Array) : void
      {
         var _loc5_:FamillyPetWindowItem = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         this.removeData();
         this._setBossCnt = param3;
         if(this._setBossCnt > 0)
         {
            this._OKBtn.enabled = false;
         }
         for each(_loc5_ in this._allItems)
         {
            _loc7_ = timeToSeconds(_loc5_.time);
            if(_loc5_.day < param1)
            {
               _loc5_.disable();
            }
            else if(_loc5_.day == param1)
            {
               if(_loc7_ < param2)
               {
                  _loc5_.disable();
               }
               else
               {
                  _loc5_.enable();
               }
            }
            else
            {
               _loc5_.enable();
            }
         }
         for each(_loc6_ in param4)
         {
            _loc8_ = timeToSeconds(this._allItems[_loc6_].time);
            _loc9_ = int(this._allItems[_loc6_].day);
            if(param1 < _loc9_)
            {
               this._allItems[_loc6_].state = FamillyPetWindowItem.STATE_SELECTED;
            }
            else if(param1 == _loc9_)
            {
               if(param2 >= _loc8_ && param2 <= _loc8_ + 1800)
               {
                  this._allItems[_loc6_].state = FamillyPetWindowItem.STATE_HAPPENING;
               }
               else if(param2 > _loc8_ + 1800)
               {
                  this._allItems[_loc6_].state = FamillyPetWindowItem.STATE_OVER;
               }
               else
               {
                  this._allItems[_loc6_].state = FamillyPetWindowItem.STATE_SELECTED;
               }
            }
            else if(param1 > _loc9_)
            {
               this._allItems[_loc6_].state = FamillyPetWindowItem.STATE_OVER;
            }
            if(this._selectedItems.indexOf(this._allItems[_loc6_]) == -1)
            {
               this._selectedItems.push(this._allItems[_loc6_]);
            }
         }
      }
      
      private function initItem() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:FamillyPetWindowItem = null;
         _loc1_ = new LineHPicF();
         _loc1_.x = 10;
         _loc1_.y = this._listLabel.y + this._listLabel.height + 2;
         addChild(_loc1_);
         _loc2_ = 1;
         while(_loc2_ < 8)
         {
            _loc3_ = new LineHPicF();
            _loc3_.x = 10;
            _loc3_.y = this._listLabel.y + this._listLabel.height + 2 + 23 * _loc2_;
            _loc3_.width = width - 20;
            addChild(_loc3_);
            _loc4_ = new FamillyPetWindowItem(_loc2_);
            addChild(_loc4_);
            _loc4_.x = _loc3_.x;
            _loc4_.y = _loc3_.y - _loc4_.height - 1;
            _loc4_.index = _loc2_;
            _loc4_.state = FamillyPetWindowItem.STATE_NOTSELECTED;
            this._allItems.push(_loc4_);
            _loc2_++;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         ProgressView.hideProgress(this);
         EventManager.removeEventListener(FamillyPetItemSelectEvent.FamillyPetItemSelect,this.itemClickedHandle);
         this._OKBtn.removeEventListener(MouseEvent.CLICK,this.OKBtnClickHandler);
      }
      
      private function itemClickedHandle(param1:FamillyPetItemSelectEvent) : void
      {
         var _loc2_:FamillyPetWindowItem = null;
         _loc2_ = this._allItems[param1.index - 1];
         if(this._selectedItems.indexOf(_loc2_) == -1)
         {
            this._selectedItems.push(_loc2_);
            _loc2_.state = FamillyPetWindowItem.STATE_SELECTED;
            if(this._selectedItems.length > 2)
            {
               this._selectedItems[0].state = FamillyPetWindowItem.STATE_NOTSELECTED;
               this._selectedItems.splice(0,1);
            }
         }
         else
         {
            this._selectedItems.splice(this._selectedItems.indexOf(_loc2_),1);
            _loc2_.state = FamillyPetWindowItem.STATE_NOTSELECTED;
         }
      }
      
      private function OKBtnClickHandler(param1:MouseEvent) : void
      {
         if(FamillyManager.getInstance().isManager || FamillyManager.getInstance().myFamillyInfo.rank == FamillyManager.RANK_FU_ZHU_ZHANG)
         {
            if(FamillyManager.getInstance().myFamillyInfo.level >= 3)
            {
               if(Boolean(this._selectedItems[0]) && !this._selectedItems[1])
               {
                  API.client.requestSetBanghuiBossTime(this._selectedItems[0].index - 1,-1);
               }
               else if(Boolean(this._selectedItems[0]) && Boolean(this._selectedItems[1]))
               {
                  API.client.requestSetBanghuiBossTime(this._selectedItems[0].index - 1,this._selectedItems[1].index - 1);
               }
               else
               {
                  API.client.requestSetBanghuiBossTime(-1,-1);
               }
            }
            else
            {
               API.ui.addNotice(LangUtil.get("FAMILLY_PET_WINDOW_LEVELTIP"));
            }
         }
         else
         {
            API.ui.addNotice(LangUtil.get("FAMILLY_PET_WINDOW_CONFIRMTIP"));
         }
      }
      
      public function initView() : void
      {
         var _loc4_:Object = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.BangHui,"boss");
         var _loc2_:int = int(this._allItems.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc1_,["time",_loc3_]);
            this._allItems[_loc3_].initItemText(_loc4_.day,_loc4_.timePoint);
            _loc3_++;
         }
         if(this._setBossCnt > 0)
         {
            this._OKBtn.enabled = false;
         }
         else
         {
            this._OKBtn.enabled = true;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("FAMILLY_PET_WINDOW_TITLE");
         this._listLabel = new MGlowLabel();
         this._listLabel.color = UIConfig.UI_ORANGE;
         this._listLabel.text = LangUtil.get("FAMILLY_PET_WINDOW_LABLE");
         this._listLabel.adjustContent = false;
         this._listLabel.width = this._listLabel.textWidth + 4;
         this._listLabel.setPosition((width - this._listLabel.width) * 0.5,50);
         addChild(this._listLabel);
         this.initItem();
         this._selectedItems = [];
         EventManager.addEventListener(FamillyPetItemSelectEvent.FamillyPetItemSelect,this.itemClickedHandle);
         this._tipText = new TextArea2(UIConfig.UI_ORANGE);
         this._tipText.setPosition(-8,235);
         this._tipText.paddingBottom = this._tipText.paddingTop = this._tipText.paddingLeft = this._tipText.paddingRight = 10;
         this._tipText.hasGlow = true;
         this._tipText.htmlText = LangUtil.get("FAMILLY_PET_WINDOW_TIP");
         this._tipText.adjustContent = true;
         this._tipText.setSize(280,80);
         this._tipText.algin = TextFieldAutoSize.CENTER;
         addChild(this._tipText);
         this._OKBtn = new MButtonF();
         this._OKBtn.width = UIConfig.btn_width_four;
         this._OKBtn.text = CN.COMMON_OK;
         this._OKBtn.x = (_width - this._OKBtn.width) * 0.5;
         this._OKBtn.y = _height - this._OKBtn.height - UIConfig.BORDER_GAP;
         addChild(this._OKBtn);
         this._OKBtn.addEventListener(MouseEvent.CLICK,this.OKBtnClickHandler,false,0,true);
      }
      
      private function removeData() : void
      {
      }
   }
}


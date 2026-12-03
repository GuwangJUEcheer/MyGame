package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   public class ZhuGongLingWindow extends UIWindow
   {
      
      private var _cancelBtn:MButton3;
      
      private var _cellArrs:Array = [];
      
      private var _okBtn:MButton3;
      
      private var _lingIds:Array = [];
      
      private var _borderSkin:DisplayObject;
      
      private var _keyPosition:Dictionary = new Dictionary(true);
      
      private var _textArea:TextArea2;
      
      public function ZhuGongLingWindow()
      {
         super(277,204,true);
      }
      
      private function clickOkBtnHandler(param1:MouseEvent) : void
      {
         var _loc3_:Object = null;
         var _loc2_:Array = [];
         for each(_loc3_ in this._keyPosition)
         {
            _loc2_.push(_loc3_);
         }
         if(_loc2_.length > 0)
         {
            API.client.requestBanghuiContribution(_loc2_);
         }
      }
      
      private function addToStageHandler(param1:Event) : void
      {
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      private function validateItem(param1:int) : Boolean
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         if(this._lingIds.length == 0)
         {
            _loc2_ = ImgUtil.getImg(ImgType.BangHui,"cost");
            _loc3_ = ObjectAccessor.getFromObject(_loc2_,["contri","item"]);
            for each(_loc4_ in _loc3_)
            {
               this._lingIds.push(int(_loc4_.id));
            }
         }
         if(this._lingIds.indexOf(param1) != -1)
         {
            return true;
         }
         return false;
      }
      
      private function dropItemHandler(param1:MouseEvent) : void
      {
         var _loc2_:SimpleItemCell = param1.currentTarget as SimpleItemCell;
         var _loc3_:ItemData = DragManager.getInstance().dragData as ItemData;
         if(_loc3_)
         {
            DragManager.getInstance().removeDragDataProxy();
            if(!this.validateItem(_loc3_.id))
            {
               API.ui.addNotice(CN.ZUGONGLING_WINDOW_SORRY_BUNENG_GONGXIAN);
               return;
            }
            if(this._keyPosition[_loc3_.position])
            {
               return;
            }
            if(_loc2_.itemData)
            {
               delete this._keyPosition[_loc2_.itemData.position];
            }
            this.addGongXianItem(_loc3_);
            _loc2_.itemData = _loc3_;
            _loc2_.label = _loc2_.itemData.count + "";
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         super.onremoveFromStage(param1);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
         this.destroy();
      }
      
      private function addGongXianItem(param1:ItemData) : void
      {
         var _loc2_:Object = new Object();
         _loc2_["itemid"] = param1.id;
         _loc2_["count"] = param1.count;
         _loc2_["position"] = param1.position;
         this._keyPosition[param1.position] = _loc2_;
      }
      
      private function clickCancelBtnHandler(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = CN.ZUGONGLING_WINDOW_TITLE;
         this._textArea = new TextArea2(UIConfig.UI_ORANGE);
         this._textArea.paddingBottom = this._textArea.paddingLeft = this._textArea.paddingRight = this._textArea.paddingTop = UIConfig.BORDER_GAP;
         this._textArea.setPosition(_contentBg.x,_contentBg.y);
         this._textArea.setSize(_contentBg.width,64);
         this._textArea.hasGlow = true;
         addChild(this._textArea);
         this._textArea.text = CN.ZUGONGLING_WINDOW_SAY;
         this._borderSkin = new MPane_background();
         this._borderSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._borderSkin.height = _contentBg.height - 65 - UIConfig.BORDER_GAP;
         this._borderSkin.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._borderSkin.y = _contentBg.y + 65;
         addChild(this._borderSkin);
         this.createCell();
         this._okBtn = new MButtonF();
         this._okBtn.width = UIConfig.btn_width_two;
         this._okBtn.isDelay = true;
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.x = 60;
         this._okBtn.y = _height - this._okBtn.height - UIConfig.BORDER_GAP;
         addChild(this._okBtn);
         this._okBtn.addEventListener(MouseEvent.CLICK,this.clickOkBtnHandler,false,0,true);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.width = UIConfig.btn_width_two;
         this._cancelBtn.text = CN.COMMON_CANCEL;
         this._cancelBtn.x = _width - this._cancelBtn.width - 60;
         this._cancelBtn.y = this._okBtn.y;
         addChild(this._cancelBtn);
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.clickCancelBtnHandler,false,0,true);
         addEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler,false,0,true);
      }
      
      public function onResult(param1:Boolean) : void
      {
         if(param1)
         {
            this.destroy();
         }
      }
      
      private function itemDataChangedHandler(param1:Event) : void
      {
         var _loc3_:SimpleItemCell = null;
         var _loc4_:ItemData = null;
         var _loc5_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ < this._cellArrs.length)
         {
            _loc3_ = this._cellArrs[_loc2_];
            _loc4_ = _loc3_.itemData;
            if(_loc4_)
            {
               _loc5_ = _loc4_.position;
               _loc4_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemBySlot(_loc5_,0));
               if((Boolean(_loc4_)) && this.validateItem(_loc4_.id))
               {
                  this.addGongXianItem(_loc4_);
                  _loc3_.itemData = _loc4_;
                  _loc3_.label = _loc4_.count + "";
               }
               else
               {
                  delete this._keyPosition[_loc5_];
                  _loc3_.itemData = null;
               }
            }
            _loc2_++;
         }
      }
      
      private function destroy() : void
      {
         var _loc2_:SimpleItemCell = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._cellArrs.length)
         {
            _loc2_ = this._cellArrs[_loc1_];
            _loc2_.itemData = null;
            _loc1_++;
         }
         this._keyPosition = new Dictionary(true);
      }
      
      private function createCell() : void
      {
         var _loc3_:SimpleItemCell = null;
         var _loc1_:Number = this._borderSkin.x + 3;
         var _loc2_:int = 0;
         while(_loc2_ < 6)
         {
            _loc3_ = new SimpleItemCell();
            _loc3_.x = _loc1_;
            _loc3_.y = this._borderSkin.y + (this._borderSkin.height - _loc3_.height) / 2;
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,this.dropItemHandler,false,0,true);
            addChild(_loc3_);
            _loc1_ += _loc3_.width + 1;
            this._cellArrs.push(_loc3_);
            _loc2_++;
         }
      }
   }
}


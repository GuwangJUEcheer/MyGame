package com.mxw.uifl.controls.familly
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class FamillyPopUpWindow extends Sprite
   {
      
      private static const MIN_TEXT_HEIGHT:Number = 51;
      
      public var _cancelBtn:MButton3;
      
      private var _checkBox:MCheckBox;
      
      private var _okFun:Function;
      
      private var _background:DisplayObject;
      
      private var _data:Object;
      
      private var _okBtn:MButton3;
      
      private var _closeBtn:DisplayObject;
      
      private var _cancelFun:Function;
      
      private var _label:MLabel;
      
      private var _textArea:TextArea2;
      
      public function FamillyPopUpWindow()
      {
         super();
         this.createChildren();
      }
      
      public static function popUpWindow(param1:String, param2:Object, param3:Function = null, param4:String = "", param5:Function = null, param6:String = "", param7:Boolean = true, param8:String = "") : FamillyPopUpWindow
      {
         if(!param6)
         {
            param6 = LangUtil.get("COMMON_CANCEL");
         }
         var _loc9_:FamillyPopUpWindow = new FamillyPopUpWindow();
         _loc9_.updateView(param1,param2,param4,param6,param3,param5,param8);
         PopUpMananger.centerWindow(_loc9_,param7);
         return _loc9_;
      }
      
      private function clickOkBtnHandler(param1:MouseEvent) : void
      {
         if(this._okFun != null)
         {
            if(this._checkBox.visible)
            {
               this._okFun(this._data,this._checkBox.selected);
            }
            else
            {
               this._okFun(this._data);
            }
         }
         this.destroy();
      }
      
      private function updateView(param1:String, param2:Object, param3:String, param4:String, param5:Function, param6:Function, param7:String) : void
      {
         this._data = param2;
         this._textArea.htmlText = param1;
         if(param3)
         {
            this._okBtn.text = param3;
         }
         this._cancelBtn.text = param4;
         if(param7)
         {
            this._checkBox.visible = true;
            this._checkBox.text = param7;
         }
         this._okFun = param5;
         this._cancelFun = param6;
         CallaterManager.callater(this.updateDisplayList);
      }
      
      private function clickCancelBtnHandler(param1:MouseEvent) : void
      {
         if(this._cancelFun != null)
         {
            if(this._checkBox.visible)
            {
               this._cancelFun(this._data,this._checkBox.selected);
            }
            else
            {
               this._cancelFun(this._data);
            }
         }
         this.destroy();
      }
      
      private function createChildren() : void
      {
         this._background = new FamillyPopupWindowSkin();
         addChild(this._background);
         this._label = BaseUtil.getLabel("");
         this._label.bold = true;
         this._label.y = 2;
         this._label.width = this._background.width;
         this._label.align = "center";
         addChild(this._label);
         this._textArea = new TextArea2();
         this._textArea.paddingLeft = this._textArea.paddingRight = this._textArea.paddingBottom = this._textArea.paddingTop = UIConfig.CONTENT_GAP;
         this._textArea.setPosition(5,25);
         this._textArea.setSize(this._background.width - 12,70);
         this._textArea.hasGlow = true;
         addChild(this._textArea);
         this._checkBox = new MCheckBoxF();
         this._checkBox.isScale9Grid = true;
         this._checkBox.x = 9;
         addChild(this._checkBox);
         this._checkBox.visible = false;
         this._okBtn = new MButtonF();
         this._okBtn.isScale9Grid = true;
         this._okBtn.text = CN.COMMON_OK;
         this._okBtn.x = 35;
         addChild(this._okBtn);
         this._okBtn.addEventListener(MouseEvent.CLICK,this.clickOkBtnHandler,false,0,true);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.isScale9Grid = true;
         this._cancelBtn.text = CN.COMMON_CANCEL;
         this._cancelBtn.x = this._background.width - this._cancelBtn.width - 35;
         addChild(this._cancelBtn);
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.clickCancelBtnHandler,false,0,true);
         this._closeBtn = new MWindowCloseBtnF();
         addChild(this._closeBtn);
         this._closeBtn.x = width - this._closeBtn.width - 7;
         this._closeBtn.y = 2;
         this._closeBtn.visible = false;
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.handleCloseClick);
      }
      
      public function set closeBtnVisible(param1:Boolean) : void
      {
         this._closeBtn.visible = param1;
      }
      
      public function set windowWidth(param1:Number) : void
      {
         this._background.width = param1;
         this._textArea.width = this._background.width - 12;
         CallaterManager.callater(this.updateDisplayList);
      }
      
      public function hideCancelButton() : void
      {
         this._cancelBtn.visible = false;
         this._okBtn.x = (this._background.width - this._okBtn.width) / 2;
      }
      
      public function set title(param1:String) : void
      {
         this._label.text = param1;
         this._label.x = this._background.width - this._label.width >> 1;
      }
      
      private function updateDisplayList() : void
      {
         var _loc1_:Number = this._textArea.textField.textHeight + this._textArea.paddingBottom + this._textArea.paddingTop + 6;
         this._textArea.height = _loc1_;
         this._textArea.invalidateLayout();
         if(this._checkBox.visible)
         {
            this._checkBox.y = this._textArea.y + _loc1_ + 10;
            _loc1_ += 30;
         }
         if(_loc1_ > FamillyPopUpWindow.MIN_TEXT_HEIGHT)
         {
            this._background.height = this._textArea.y + _loc1_ + 43;
         }
         this._okBtn.y = this._background.height - this._okBtn.height - 12;
         this._cancelBtn.y = this._okBtn.y;
         this._cancelBtn.x = this._background.width - this._cancelBtn.width - 35;
         this._closeBtn.x = width - this._closeBtn.width - 7;
         this._closeBtn.y = 2;
      }
      
      private function handleCloseClick(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         PopUpMananger.removeWindow(this);
      }
   }
}


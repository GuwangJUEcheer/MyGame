package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.events.MouseEvent;
   
   public class KuaFuJingJiSureWindow extends UIWindow
   {
      
      private var _cancelBtn:MButton3;
      
      private var _callBack:Function;
      
      private var _textField:TextArea2;
      
      private var _args:Array;
      
      private var _keepBtn:MButton3;
      
      public function KuaFuJingJiSureWindow()
      {
         super(365,230,true);
      }
      
      public function setCallBack(param1:Function, param2:Array) : void
      {
         this._callBack = param1;
         this._args = param2;
      }
      
      private function cancelClickHandler(param1:MouseEvent) : void
      {
         if(this._callBack != null)
         {
            if(this._args)
            {
               if(this._args.length == 0)
               {
                  this._callBack();
               }
               else if(this._args.length == 1)
               {
                  this._callBack(this._args[0]);
               }
               else if(this._args.length == 2)
               {
                  this._callBack(this._args[0],this._args[1]);
               }
               else if(this._args.length == 3)
               {
                  this._callBack(this._args[0],this._args[1],this._args[2]);
               }
               else if(this._args.length == 4)
               {
                  this._callBack(this._args[0],this._args[1],this._args[2],this._args[3]);
               }
               else if(this._args.length == 5)
               {
                  this._callBack(this._args[0],this._args[1],this._args[2],this._args[3],this._args[4]);
               }
            }
            else
            {
               this._callBack();
            }
         }
         onCloseBtnClick(null);
      }
      
      private function keepClickHandler(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("COMMON_TIP");
         closeBtn.visible = false;
         this._textField = new TextArea2();
         this._textField.paddingH = this._textField.paddingV = UIConfig.CONTENT_GAP;
         this._textField.hasGlow = true;
         this._textField.setPosition(_contentBg.x,_contentBg.y);
         this._textField.setSize(_contentBg.width,_contentBg.height);
         this._textField.htmlText = LangUtil.get("KUAFU3V3_SURE_DESC");
         addChild(this._textField);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.x = 40;
         this._cancelBtn.y = _height - this._cancelBtn.height - UIConfig.BORDER_GAP;
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.cancelClickHandler);
         this._cancelBtn.text = LangUtil.get("KUAFU3V3_SURE_CANCEL");
         addChild(this._cancelBtn);
         this._keepBtn = new MButtonF();
         this._keepBtn.x = _width - this._keepBtn.width - 40;
         this._keepBtn.y = this._cancelBtn.y;
         this._keepBtn.addEventListener(MouseEvent.CLICK,this.keepClickHandler);
         this._keepBtn.text = LangUtil.get("KUAFU3V3_SURE_KEEP");
         addChild(this._keepBtn);
         this._cancelBtn.isScale9Grid = this._keepBtn.isScale9Grid = true;
      }
   }
}


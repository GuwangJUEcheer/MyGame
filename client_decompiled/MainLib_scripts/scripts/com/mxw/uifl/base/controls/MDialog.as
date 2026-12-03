package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class MDialog extends Sprite
   {
      
      public static var DIALOG_WIDTH:Number = 302;
      
      public static var CONTENT_WIDTH:Number = 190;
      
      public static const OK:int = 1;
      
      public static const CANCEL:int = 2;
      
      private static const CHECK_BOX_DIALOG:int = 0;
      
      private static const INPUT_DIALOG:int = 4;
      
      private static const MESSAGE_DIALOG:int = 5;
      
      private static const BOTTOM_HEIGHT:Number = 50;
      
      public var cancelBtn:MButton3;
      
      private var handlerCancelParam:Array = [];
      
      public var messege:String;
      
      public var bg1:Sprite;
      
      public var bg2:Sprite;
      
      private var _isFocus:Boolean;
      
      private var dialogType:int;
      
      public var checkBox:MCheckBox;
      
      public var data:Object;
      
      private var textColor:uint = 16777215;
      
      public var line1:Sprite;
      
      public var line2:Sprite;
      
      public var input:MTextInput2;
      
      private var handler:Function;
      
      public var textArea:TextField;
      
      public var okBtn:MButton3;
      
      private var handlerOkParam:Array = [];
      
      public function MDialog()
      {
         super();
         this.createChildren();
         this.init();
      }
      
      public static function showCheckBoxDialog(param1:String, param2:Boolean = false, param3:Function = null, param4:String = "", param5:Boolean = true) : MDialog
      {
         var panelHeight:Number;
         var cancelHandler:Function;
         var pane:MDialog = null;
         var contentHeight:Number = Number(NaN);
         var msg:String = param1;
         var isSelected:Boolean = param2;
         var finishHandler:Function = param3;
         var text:String = param4;
         var modal:Boolean = param5;
         pane = new MDialog();
         pane.dialogType = CHECK_BOX_DIALOG;
         pane.createTextArea();
         pane.setMessage(msg);
         pane.createCheckBox();
         pane.checkBox.y = pane.textArea.y + pane.textArea.height + UIConfig.CONTENT_GAP;
         pane.checkBox.selected = isSelected;
         if(text)
         {
            pane.checkBox.text = text;
         }
         pane.checkBox.x = (DIALOG_WIDTH - pane.checkBox.width) / 2;
         contentHeight = pane.textArea.y + pane.textArea.height;
         panelHeight = pane.checkBox.y + pane.checkBox.height + MDialog.BOTTOM_HEIGHT;
         pane.createOkBtn();
         pane.createCancelBtn();
         pane.okBtn.y = pane.cancelBtn.y = panelHeight - pane.cancelBtn.height - UIConfig.BORDER_GAP - 8;
         pane.handler = finishHandler;
         pane.handlerCancelParam.push(null);
         pane.okBtn.addEventListener(MouseEvent.CLICK,function():void
         {
            if(pane.handler != null)
            {
               pane.handler(pane.checkBox.selected);
            }
         });
         cancelHandler = function():void
         {
            if(pane.handler != null)
            {
               pane.handler(null);
            }
         };
         pane.cancelBtn.addEventListener(MouseEvent.CLICK,cancelHandler);
         pane.drawBackground(panelHeight,contentHeight);
         pane.line2.visible = true;
         pane.line2.y = pane.checkBox.y + pane.checkBox.height + UIConfig.BUTTON_GAP;
         PopUpMananger.centerWindow(pane,modal);
         return pane;
      }
      
      public static function showEquipDialog(param1:String, param2:Object, param3:Function = null, param4:Boolean = true, param5:uint = 16777215) : MDialog
      {
         var pane:MDialog = null;
         var contentHeight:Number = Number(NaN);
         var panelHeight:Number = Number(NaN);
         var msg:String = param1;
         var data:Object = param2;
         var finishHandler:Function = param3;
         var modal:Boolean = param4;
         var textColor:uint = param5;
         if(!msg)
         {
            return null;
         }
         pane = new MDialog();
         pane.data = data;
         pane.textColor = textColor;
         pane.createTextArea();
         pane.setMessage(msg);
         pane.dialogType = MESSAGE_DIALOG;
         contentHeight = pane.textArea.y + pane.textArea.height;
         panelHeight = contentHeight + MDialog.BOTTOM_HEIGHT;
         pane.handler = finishHandler;
         pane.handlerCancelParam.push(CANCEL);
         pane.createCancelBtn();
         pane.cancelBtn.y = panelHeight - pane.cancelBtn.height - UIConfig.BORDER_GAP - 8;
         pane.createOkBtn();
         pane.okBtn.y = panelHeight - pane.okBtn.height - UIConfig.BORDER_GAP - 8;
         pane.okBtn.text = LangUtil.get("SHOP_BUY");
         pane.okBtn.addEventListener(MouseEvent.CLICK,function():void
         {
            if(pane.handler != null)
            {
               pane.handler(pane.data);
            }
         });
         pane.drawBackground(panelHeight,contentHeight);
         PopUpMananger.centerWindow(pane,modal);
         return pane;
      }
      
      public static function showMessageDialog(param1:String, param2:Stage, param3:Function = null, param4:Boolean = true, param5:int = 1, param6:uint = 16777215, param7:Boolean = true, param8:Number = 0) : MDialog
      {
         var contentHeight:Number;
         var panelHeight:Number;
         var pane:MDialog = null;
         var msg:String = param1;
         var stage:Stage = param2;
         var finishHandler:Function = param3;
         var modal:Boolean = param4;
         var buttons:int = param5;
         var textColor:uint = param6;
         var bl:Boolean = param7;
         if(msg == null || msg == "")
         {
            return null;
         }
         pane = new MDialog();
         if(param8 > DIALOG_WIDTH)
         {
            DIALOG_WIDTH = param8;
            CONTENT_WIDTH = param8 - 19;
            pane.bg1.width = DIALOG_WIDTH;
            pane.bg2.width = CONTENT_WIDTH;
            pane.line1.width = DIALOG_WIDTH - 28;
            pane.line2.width = DIALOG_WIDTH - 15;
         }
         pane.textColor = textColor;
         pane.createTextArea();
         pane.setMessage(msg,bl);
         pane.dialogType = MESSAGE_DIALOG;
         contentHeight = pane.textArea.y + pane.textArea.height;
         panelHeight = contentHeight + MDialog.BOTTOM_HEIGHT;
         pane.handler = finishHandler;
         pane.handlerCancelParam.push(CANCEL);
         if((buttons & CANCEL) == CANCEL)
         {
            pane.createCancelBtn();
            pane.cancelBtn.y = panelHeight - pane.cancelBtn.height - UIConfig.BORDER_GAP - 8;
            pane.cancelBtn.addEventListener(MouseEvent.CLICK,function():void
            {
               if(pane.handler != null)
               {
                  pane.handler(CANCEL);
               }
            });
         }
         if((buttons & OK) == OK)
         {
            pane.createOkBtn();
            pane.okBtn.y = panelHeight - pane.okBtn.height - UIConfig.BORDER_GAP - 8;
            pane.okBtn.addEventListener(MouseEvent.CLICK,function():void
            {
               if(pane.handler != null)
               {
                  pane.handler(OK);
               }
            });
         }
         if(!((buttons & CANCEL) == CANCEL && (buttons & OK) == OK))
         {
            if((buttons & CANCEL) == CANCEL)
            {
               pane.cancelBtn.x = (DIALOG_WIDTH - pane.cancelBtn.width) / 2;
            }
            else if((buttons & OK) == OK)
            {
               pane.okBtn.x = (DIALOG_WIDTH - pane.okBtn.width) / 2;
            }
         }
         pane.drawBackground(panelHeight,contentHeight);
         PopUpMananger.centerWindow(pane,modal);
         return pane;
      }
      
      public static function showInputDialog(param1:String, param2:Stage, param3:Function = null, param4:String = "", param5:Boolean = true, param6:Boolean = false, param7:Object = null) : MDialog
      {
         var contentHeight:Number;
         var cancelHandler:Function;
         var pane:MDialog = null;
         var panelHeight:Number = Number(NaN);
         var msg:String = param1;
         var stage:Stage = param2;
         var finishHandler:Function = param3;
         var defaultValue:String = param4;
         var modal:Boolean = param5;
         var displayAsPassword:Boolean = param6;
         var data:Object = param7;
         pane = new MDialog();
         pane.dialogType = INPUT_DIALOG;
         pane.createTextArea("left");
         pane.setMessage(msg);
         pane.createInputText();
         pane.input.displayAsPassword = displayAsPassword;
         pane.line1.visible = true;
         pane.line1.y = pane.textArea.y + pane.textArea.height + 2;
         pane.input.y = pane.textArea.y + pane.textArea.height + UIConfig.CONTENT_GAP;
         pane.data = data;
         if(defaultValue)
         {
            pane.input.text = defaultValue;
            if(stage != null)
            {
               API.resetFocus(pane.input);
            }
         }
         contentHeight = pane.input.y + pane.input.height + UIConfig.BORDER_GAP;
         panelHeight = contentHeight + MDialog.BOTTOM_HEIGHT;
         pane.createOkBtn();
         pane.createCancelBtn();
         pane.okBtn.y = pane.cancelBtn.y = panelHeight - pane.cancelBtn.height - UIConfig.BORDER_GAP - 8;
         pane.handler = finishHandler;
         pane.handlerCancelParam.push(null);
         pane.okBtn.addEventListener(MouseEvent.CLICK,function():void
         {
            if(pane.handler != null)
            {
               if(pane.data)
               {
                  pane.handler(pane.input.text,pane.data);
               }
               else
               {
                  pane.handler(pane.input.text);
               }
            }
         });
         cancelHandler = function():void
         {
            if(pane.handler != null)
            {
               if(pane.data)
               {
                  pane.handler(null,null);
               }
               else
               {
                  pane.handler(null);
               }
            }
         };
         pane.cancelBtn.addEventListener(MouseEvent.CLICK,cancelHandler);
         pane.drawBackground(panelHeight,contentHeight);
         PopUpMananger.centerWindow(pane,modal);
         return pane;
      }
      
      private function onRemoveStageHand(param1:Event) : void
      {
         API.gameKey.setKeyControl(-1,-1);
         API.resetFocus();
      }
      
      private function init() : void
      {
         DIALOG_WIDTH = this.bg1.width;
         CONTENT_WIDTH = this.bg2.width;
         this.addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand,false,0,true);
         this.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveStageHand,false,0,true);
         this.line1.visible = this.line2.visible = false;
         this.addKeyDownEvent();
      }
      
      private function drawBackground(param1:Number, param2:Number) : void
      {
         this.bg1.height = param1;
         this.bg2.height = param2;
      }
      
      private function createChildren() : void
      {
         this.bg1 = new MDilog_bgSkin();
         this.bg1.width = 302;
         this.bg1.height = 182;
         addChild(this.bg1);
         this.bg2 = new MYellow_background();
         this.bg2.x = this.bg2.y = 6;
         this.bg2.width = 283;
         this.bg2.height = 80;
         addChild(this.bg2);
         this.line1 = new LineHPicF();
         this.line1.width = 274;
         this.line1.x = 12;
         this.line1.y = 55;
         addChild(this.line1);
         this.line2 = new DialogLine();
         this.line2.width = 287;
         this.line2.x = 3;
         this.line2.y = 140;
         addChild(this.line2);
      }
      
      public function set isFocus(param1:Boolean) : void
      {
         this._isFocus = param1;
         if(this._isFocus)
         {
            this.onRemoveStageHand(null);
         }
      }
      
      private function removeKeyDownEvent() : void
      {
         removeEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
         API.ui.content.chatPane.addKeyDownEvent();
      }
      
      private function addCloseListener(param1:MButton3) : void
      {
         if(PopUpMananger.stage)
         {
            API.resetFocus();
         }
         param1.addEventListener(MouseEvent.CLICK,this.destroy,false,0,true);
      }
      
      private function addKeyDownEvent() : void
      {
         addEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
         API.ui.content.chatPane.removeKeyDownEvent();
      }
      
      private function createCheckBox() : void
      {
         this.checkBox = new MCheckBoxF();
         addChild(this.checkBox);
         this.checkBox.visible = true;
         this.checkBox.x = UIConfig.BORDER_GAP;
      }
      
      public function setMessage(param1:String, param2:Boolean = true) : void
      {
         if(param2)
         {
            this.messege = param1;
            this.textArea.htmlText = "<font color=\'#" + this.textColor.toString(16) + "\'>" + param1 + "</font>";
         }
         else
         {
            this.messege = this.textArea.text;
            this.textArea.htmlText = param1;
         }
         this.textArea.height = this.textArea.textHeight + 8;
      }
      
      private function createOkBtn() : void
      {
         this.okBtn = new MButtonF();
         this.okBtn.isScale9Grid = true;
         addChild(this.okBtn);
         this.okBtn.text = CN.COMMON_OK;
         this.addCloseListener(this.okBtn);
         this.okBtn.x = 77;
      }
      
      public function get isFocus() : Boolean
      {
         return this._isFocus;
      }
      
      protected function __onKeyDown(param1:KeyboardEvent) : void
      {
         var _loc2_:Array = null;
         if(param1.keyCode == KeyCode.KEY_ENTER)
         {
            if(param1.keyCode == KeyCode.KEY_ENTER)
            {
               if(!this.okBtn.enabled)
               {
                  return;
               }
               switch(this.dialogType)
               {
                  case CHECK_BOX_DIALOG:
                     this.handlerOkParam.push(this.checkBox.selected);
                     break;
                  case INPUT_DIALOG:
                     this.handlerOkParam.push(this.input.text);
                     break;
                  case MESSAGE_DIALOG:
                     this.handlerOkParam.push(OK);
               }
               _loc2_ = this.handlerOkParam;
            }
            else if(param1.keyCode == KeyCode.KEY_ESC)
            {
               if(!this.cancelBtn.enabled)
               {
                  return;
               }
               _loc2_ = this.handlerCancelParam;
            }
            if(this.handler != null && Boolean(_loc2_))
            {
               if(_loc2_.length == 1)
               {
                  this.handler(_loc2_[0]);
               }
               else if(_loc2_.length == 2)
               {
                  this.handler(_loc2_[0],_loc2_[1]);
               }
            }
            this.handler = null;
            this.handlerOkParam = [];
            this.handlerCancelParam = [];
            this.destroy();
         }
      }
      
      private function createCancelBtn() : void
      {
         this.cancelBtn = new MButtonF();
         this.cancelBtn.isScale9Grid = true;
         addChild(this.cancelBtn);
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.addCloseListener(this.cancelBtn);
         this.cancelBtn.x = 186;
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         if(!this.isFocus)
         {
            stage.stageFocusRect = false;
            API.gameKey.setKeyControl(1,1);
            API.resetFocus(this);
         }
      }
      
      public function set okBtnTxt(param1:String) : void
      {
         if(Boolean(param1) && Boolean(this.okBtn))
         {
            this.okBtn.text = param1;
         }
      }
      
      private function createTextArea(param1:String = "center") : void
      {
         var _loc2_:TextFormat = null;
         if(!this.textArea)
         {
            this.textArea = new TextField();
            this.textArea.multiline = true;
            this.textArea.wordWrap = true;
            this.textArea.width = CONTENT_WIDTH - UIConfig.CONTENT_GAP * 2;
            _loc2_ = new TextFormat();
            _loc2_.align = param1;
            _loc2_.size = 12;
            _loc2_.font = CN.COMMON_FONT;
            _loc2_.color = this.textColor;
            this.textArea.defaultTextFormat = _loc2_;
            this.textArea.x = this.bg2.x + UIConfig.CONTENT_GAP;
            this.textArea.y = this.bg2.y + UIConfig.CONTENT_GAP;
            this.textArea.selectable = false;
            addChild(this.textArea);
         }
      }
      
      public function destroy(param1:Event = null) : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         if(hasEventListener(KeyboardEvent.KEY_DOWN))
         {
            this.removeKeyDownEvent();
         }
         PopUpMananger.removeWindow(this);
         API.resetFocus();
      }
      
      private function createInputText() : void
      {
         this.input = new MTextInput2();
         this.input.enableInput = true;
         addChild(this.input);
         this.input.x = (DIALOG_WIDTH - CONTENT_WIDTH) / 2;
         this.input.width = CONTENT_WIDTH - UIConfig.CONTENT_GAP * 2;
      }
   }
}


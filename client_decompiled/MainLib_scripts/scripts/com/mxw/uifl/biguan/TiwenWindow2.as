package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class TiwenWindow2 extends MWindow
   {
      
      private static var _maskAlpha:Number = 0;
      
      private static var _maskColor:uint = 0;
      
      public var curCheckBox:MCheckBox;
      
      private var isComplete:Boolean = false;
      
      public var checkBox_0:MCheckBox;
      
      public var checkBox_1:MCheckBox;
      
      public var mask_0:Sprite;
      
      public var mask_1:Sprite;
      
      public var issueTf:TextField;
      
      private var data:Object;
      
      private var bg:ByteArrayImage;
      
      private var _height:int = 231;
      
      private var _width:int = 416;
      
      private var resultBl:Boolean = false;
      
      public var ok_Btn:MButton3;
      
      private var resultStr:String = "";
      
      private var _answer:int;
      
      public var answer_0:TextField;
      
      public var answer_1:TextField;
      
      public var gongLue0_Btn:MButton3;
      
      private var resultTf:TextField;
      
      public function TiwenWindow2()
      {
         super();
         this.init();
         isDrag = true;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.bg.hasEventListener(Event.COMPLETE))
         {
            this.bg.removeEventListener(Event.COMPLETE,this.bgComplete);
         }
         if(this.parent)
         {
            PopUpMananger.removeWindow(this);
            API.ui.content.destroyUIWindow(windowName);
         }
         ProgressView.hideProgress(this);
      }
      
      private function init() : void
      {
         ProgressView.showProgress(this,0);
         closeBtn = new PopupTipBtn();
         title = "";
         closeBtn.x = this.width - closeBtn.width - 7;
         closeBtn.y = 10;
         addChild(closeBtn);
         closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseBtnClick);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.leading = 4;
         this.issueTf = new TextField();
         this.issueTf.setTextFormat(_loc1_);
         this.issueTf.defaultTextFormat = _loc1_;
         this.issueTf.wordWrap = true;
         this.issueTf.multiline = true;
         this.issueTf.selectable = this.issueTf.mouseEnabled = false;
         this.issueTf.x = 50;
         this.issueTf.y = 35;
         this.issueTf.width = 295;
         this.issueTf.height = 90;
         this.issueTf.htmlText = "<font color=\"#832A02\"><b><font color=\"#000000\"><br/></font><br></b></font>";
         this.checkBox_0 = new MCheckBoxF();
         this.checkBox_0.text = "";
         this.checkBox_0.x = this.issueTf.x;
         this.checkBox_0.y = 115;
         this.checkBox_1 = new MCheckBoxF();
         this.checkBox_1.text = "";
         this.checkBox_1.x = this.issueTf.x;
         this.checkBox_1.y = this.checkBox_0.y + this.checkBox_0.height + 2;
         this.answer_0 = new TextField();
         this.answer_0.x = this.checkBox_0.x + this.checkBox_0.width + 2;
         this.answer_0.y = this.checkBox_0.y;
         this.answer_0.width = 270;
         this.answer_0.height = 18;
         this.answer_0.htmlText = "<font color=\"#832A02\"></font>";
         this.answer_1 = new TextField();
         this.answer_1.x = this.checkBox_1.x + this.checkBox_1.width + 2;
         this.answer_1.y = this.checkBox_1.y;
         this.answer_1.width = this.answer_0.width;
         this.answer_1.height = this.answer_0.height;
         this.answer_1.htmlText = "<font color=\"#832A02\"></font>";
         this.answer_0.selectable = this.answer_0.mouseEnabled = this.answer_1.selectable = this.answer_1.mouseEnabled = false;
         this.mask_0 = new Sprite();
         this.mask_0.x = this.answer_0.x;
         this.mask_0.y = this.answer_0.y;
         this.mask_0.buttonMode = true;
         this.mask_0.graphics.beginFill(_maskColor,_maskAlpha);
         this.mask_0.graphics.drawRect(0,0,this.answer_0.textWidth,this.answer_0.textHeight);
         this.mask_0.graphics.endFill();
         this.mask_1 = new Sprite();
         this.mask_1.buttonMode = true;
         this.mask_1.x = this.answer_1.x;
         this.mask_1.y = this.answer_1.y;
         this.mask_1.graphics.beginFill(_maskColor,_maskAlpha);
         this.mask_1.graphics.drawRect(0,0,this.answer_0.textWidth,this.answer_0.textHeight);
         this.mask_1.graphics.endFill();
         this.ok_Btn = new MButton4F();
         this.ok_Btn.x = 100;
         this.ok_Btn.y = this.checkBox_1.y + this.checkBox_1.height + 8;
         this.ok_Btn.text = CN.COMMON_OK;
         this.gongLue0_Btn = new MButton4F();
         this.gongLue0_Btn.text = CN.GATEINFO_GONGLUE;
         this.gongLue0_Btn.x = 240;
         this.gongLue0_Btn.y = this.ok_Btn.y;
         this.resultTf = new TextField();
         this.resultTf.width = this._width;
         this.resultTf.height = 20;
         this.resultTf.x = 0;
         this.resultTf.y = this._height - this.resultTf.height >> 1;
         this.resultTf.visible = false;
         this.resultTf.multiline = true;
         this.resultTf.wordWrap = true;
         this.resultTf.autoSize = TextFieldAutoSize.CENTER;
         this.resultTf.selectable = this.resultTf.mouseEnabled = false;
         background = new Sprite();
         addChild(background);
         var _loc2_:Object = ImgUtil.getImg(ImgType.UIBmp,"TiwenWindow");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["background","value"]);
         this.bg = new ByteArrayImage();
         this.bg.data = _loc3_;
         if(this.bg.imgReady)
         {
            this.completebg();
            Sprite(background).addChild(this.bg);
         }
         else
         {
            this.bg.addEventListener(Event.COMPLETE,this.bgComplete,false,0,true);
         }
         this.ok_Btn.addEventListener(MouseEvent.CLICK,this.onClickOk,false,0,true);
         this.gongLue0_Btn.addEventListener(MouseEvent.CLICK,this.onClickGonglue,false,0,true);
         this.checkBox_0.addEventListener(MouseEvent.MOUSE_UP,this.onClickCheckBox,false,0,true);
         this.checkBox_1.addEventListener(MouseEvent.MOUSE_UP,this.onClickCheckBox,false,0,true);
         this.mask_0.addEventListener(MouseEvent.CLICK,this.onClickMask,false,0,true);
         this.mask_1.addEventListener(MouseEvent.CLICK,this.onClickMask,false,0,true);
      }
      
      private function onClickGonglue(param1:MouseEvent) : void
      {
         Config.gotoXiuXingSearch();
      }
      
      private function bgComplete(param1:Event) : void
      {
         Sprite(background).addChild(this.bg);
         closeBtn.x = this.width - closeBtn.width - 7;
         closeBtn.y = 10;
         this.completebg();
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      public function setData(param1:int) : void
      {
         this.resultBl = false;
         this.removeData();
         this.data = StringTool.getXiuXingProblemObject(param1);
         if(this.isComplete)
         {
            this.startSetData();
         }
      }
      
      public function setText(param1:String) : void
      {
         this.resultBl = true;
         this.removeData();
         this.resultStr = param1;
         this.updateLayout();
         if(this.isComplete)
         {
            this.startSetData();
         }
      }
      
      private function onClickOk(param1:MouseEvent) : void
      {
         if(!this.resultBl)
         {
            API.client.requestXiuXing_answerQuestion(this._answer);
         }
         this.onCloseBtnClick(null);
      }
      
      private function onClickCheckBox(param1:MouseEvent) : void
      {
         if(this.curCheckBox == param1.target)
         {
            this.curCheckBox.selected = true;
            return;
         }
         if(this.curCheckBox)
         {
            this.curCheckBox.selected = false;
         }
         this.curCheckBox = param1.target as MCheckBox;
         this.curCheckBox.selected = true;
         switch(this.curCheckBox)
         {
            case this.checkBox_0:
               this._answer = 0;
               break;
            case this.checkBox_1:
               this._answer = 1;
         }
      }
      
      private function completebg() : void
      {
         this.isComplete = true;
         ProgressView.hideProgress(this);
         this.setAddChild();
      }
      
      override public function get width() : Number
      {
         return this._width;
      }
      
      public function updateLayout() : void
      {
         this.ok_Btn.x = this._width - this.ok_Btn.width >> 1;
         this.resultTf.x = 0;
         this.resultTf.y = this._height - this.resultTf.textHeight >> 1 - 20;
      }
      
      public function removeData() : void
      {
         this.data = null;
         this.issueTf.text = "";
         this.answer_0.text = "";
         this.answer_1.text = "";
         this.resultTf.htmlText = "";
         this.checkBox_0.visible = this.checkBox_1.visible = this.mask_0.visible = this.mask_1.visible = this.gongLue0_Btn.visible = !this.resultBl;
         this.resultTf.visible = this.resultBl;
      }
      
      private function startSetData() : void
      {
         if(this.data)
         {
            if(this.curCheckBox)
            {
               this.curCheckBox.selected = false;
            }
            this.checkBox_0.selected = true;
            this.curCheckBox = this.checkBox_0;
            this.ok_Btn.x = 100;
            this._answer = 0;
            this.issueTf.htmlText = CN.replaceString(CN.TIWEN_WINDOW_ISSUE,this.data.desc);
            this.answer_0.htmlText = "<font color=\"#832A02\">" + this.data[0].text + "</font>";
            this.answer_1.htmlText = "<font color=\"#832A02\">" + this.data[1].text + "</font>";
            this.mask_0.width = this.answer_0.textWidth;
            this.mask_1.width = this.answer_1.textWidth;
         }
         if(this.resultBl)
         {
            this.resultTf.htmlText = this.resultStr;
         }
      }
      
      private function onClickMask(param1:MouseEvent) : void
      {
         if(this.curCheckBox)
         {
            this.curCheckBox.selected = false;
         }
         switch(param1.target)
         {
            case this.mask_0:
               this._answer = 0;
               this.curCheckBox = this.checkBox_0;
               break;
            case this.mask_1:
               this._answer = 1;
               this.curCheckBox = this.checkBox_1;
         }
         this.curCheckBox.selected = true;
      }
      
      private function setAddChild() : void
      {
         addChild(this.mask_0);
         addChild(this.mask_1);
         addChild(this.issueTf);
         addChild(this.answer_0);
         addChild(this.answer_1);
         addChild(this.checkBox_0);
         addChild(this.checkBox_1);
         addChild(this.ok_Btn);
         addChild(this.gongLue0_Btn);
         addChild(this.resultTf);
         setChildIndex(closeBtn,1);
         this.startSetData();
      }
   }
}


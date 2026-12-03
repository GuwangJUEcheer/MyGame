package com.mxw.uifl.controls.twoPassword
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class SetPasswordPane3 extends UIWindow
   {
      
      private static var _dataProvider:Array = [LangUtil.get("SEPPASSWORDPANE_3_TEXT_1"),LangUtil.get("SEPPASSWORDPANE_3_TEXT_2"),LangUtil.get("SEPPASSWORDPANE_3_TEXT_3"),LangUtil.get("SEPPASSWORDPANE_3_TEXT_4"),LangUtil.get("SEPPASSWORDPANE_3_TEXT_5"),LangUtil.get("SEPPASSWORDPANE_3_TEXT_6"),LangUtil.get("SEPPASSWORDPANE_3_TEXT_7")];
      
      private var resultLabel1:MLabel;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var inputResult2:TextField;
      
      private var processLabel:MLabel;
      
      private var pane_Type:int;
      
      private var inputResult1:TextField;
      
      private var inputProblem1:TextField;
      
      private var inputProblem2:TextField;
      
      private var tishi:TextField;
      
      private var lastBtn:MButton3;
      
      private var nextBtn:MButton3;
      
      private var resultBg1:Sprite;
      
      private var resultBg2:Sprite;
      
      private var comboBox1:MComboBox;
      
      private var comboBox2:MComboBox;
      
      private var resultLabel2:MLabel;
      
      private var problemLabel1:MLabel;
      
      private var problemLabel2:MLabel;
      
      public function SetPasswordPane3()
      {
         super(315,340);
      }
      
      private function onClickNext(param1:MouseEvent) : void
      {
         API.resetFocus();
         if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type1)
         {
            TwoPasswordManager.problem1 = this.inputProblem1.text;
            TwoPasswordManager.problem2 = this.inputProblem2.text;
            TwoPasswordManager.result1 = this.inputResult1.text;
            TwoPasswordManager.result2 = this.inputResult2.text;
            if(this.inputProblem1.text == this.inputProblem2.text)
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_2"));
               return;
            }
            if(this.inputProblem1.text == "" || this.inputProblem1.text == null)
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_3"));
               return;
            }
            if(this.inputProblem2.text == "" || this.inputProblem2.text == null)
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_4"));
               return;
            }
            if(this.inputResult1.text == "" || this.inputResult1.text == null)
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_5"));
               return;
            }
            if(this.inputResult2.text == "" || this.inputResult2.text == null)
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_6"));
               return;
            }
            API.client.requestSecondLevelPassword_sendQuestionsAndAnswers(this.inputProblem1.text,this.inputResult1.text,this.inputProblem2.text,this.inputResult2.text);
         }
         else if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type2)
         {
            if(this.inputResult1.text != TwoPasswordManager.result1 || this.inputResult2.text != TwoPasswordManager.result2)
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_7"));
               return;
            }
            API.client.requestSecondLevelPassword_sendConformQA(this.inputProblem1.text,this.inputResult1.text,this.inputProblem2.text,this.inputResult2.text);
         }
         else if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type3)
         {
            this.onCloseBtnClick(null);
         }
      }
      
      public function updateView(param1:int) : void
      {
         this.pane_Type = param1;
         if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type1)
         {
            this.comboBox1.visible = this.comboBox2.visible = true;
            this.inputProblem1.visible = this.inputProblem2.visible = false;
            this.inputProblem1.mouseEnabled = this.inputProblem1.selectable = this.inputProblem2.mouseEnabled = this.inputProblem2.selectable = true;
            this.inputProblem1.text = TwoPasswordManager.problem1;
            this.inputProblem2.text = TwoPasswordManager.problem2;
            this.comboBox1.text = TwoPasswordManager.problem1;
            this.comboBox2.text = TwoPasswordManager.problem2;
            this.inputResult1.text = TwoPasswordManager.result1;
            this.inputResult2.text = TwoPasswordManager.result2;
            this.processLabel.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_8");
            this.resultLabel1.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_10");
            this.resultLabel2.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_12");
            this.tishi.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_13");
            this.tishi.x = this.background3.x + 5;
            this.tishi.y = this.resultBg2.y + this.resultBg2.height + 5;
            this.nextBtn.text = LangUtil.get("NEXT_BTN_TEXT");
         }
         else if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type2)
         {
            this.comboBox1.visible = this.comboBox2.visible = false;
            this.inputProblem1.visible = this.inputProblem2.visible = true;
            this.inputProblem1.mouseEnabled = this.inputProblem1.selectable = this.inputProblem2.mouseEnabled = this.inputProblem2.selectable = false;
            API.resetFocus(this.inputResult1);
            this.inputResult1.text = this.inputResult2.text = "";
            this.inputProblem1.text = TwoPasswordManager.problem1;
            this.inputProblem2.text = TwoPasswordManager.problem2;
            this.processLabel.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_14");
            this.tishi.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_15");
            this.tishi.x = this.background3.x + 5;
            this.tishi.y = this.resultBg2.y + this.resultBg2.height + 5;
            this.resultLabel1.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_16");
            this.resultLabel2.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_17");
            this.nextBtn.text = LangUtil.get("WANCHENG");
         }
         else if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type3)
         {
            this.comboBox1.visible = this.comboBox2.visible = false;
            this.inputProblem1.visible = this.inputProblem2.visible = true;
            this.inputProblem1.mouseEnabled = this.inputProblem1.selectable = this.inputProblem2.mouseEnabled = this.inputProblem2.selectable = false;
            this.inputResult1.text = this.inputResult2.text = "";
            this.processLabel.htmlText = "";
            this.tishi.htmlText = CN.replaceString(LangUtil.get("SEPPASSWORDPANE_3_TEXT_18"),TwoPasswordManager.deleteCount);
            this.tishi.x = this.background3.x + (this.background3.width - this.tishi.textWidth) / 2;
            this.tishi.y = this.resultBg2.y + this.resultBg2.height + 15;
            this.resultLabel1.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_16");
            this.resultLabel2.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_17");
            this.lastBtn.text = LangUtil.get("FRIEND_DEL");
            this.nextBtn.text = LangUtil.get("COMMON_CANCEL");
            title = LangUtil.get("SEPPASSWORDPANE_3_TITLE_2");
         }
      }
      
      private function onSelectProblem1(param1:ListEvent) : void
      {
         var _loc2_:Object = param1.item;
         if(_loc2_.data == LangUtil.get("SEPPASSWORDPANE_3_TEXT_7"))
         {
            this.inputProblem1.visible = true;
            this.comboBox1.text = this.inputProblem1.text = "";
            API.resetFocus(this.inputProblem1);
         }
         else
         {
            this.inputProblem1.visible = false;
            this.inputProblem1.text = _loc2_.data;
            API.resetFocus();
         }
      }
      
      private function onSelectProblem2(param1:ListEvent) : void
      {
         var _loc2_:Object = param1.item;
         if(_loc2_.data == LangUtil.get("SEPPASSWORDPANE_3_TEXT_7"))
         {
            this.inputProblem2.visible = true;
            this.comboBox2.text = this.inputProblem2.text = "";
            API.resetFocus(this.inputProblem2);
         }
         else
         {
            this.inputProblem2.visible = false;
            this.inputProblem2.text = _loc2_.data;
            API.resetFocus();
         }
      }
      
      override public function initWindow() : void
      {
         this.inputProblem1.text = TwoPasswordManager.problem1;
         this.inputProblem2.text = TwoPasswordManager.problem2;
         this.inputResult1.text = TwoPasswordManager.result1;
         this.inputResult2.text = TwoPasswordManager.result2;
         this.pane_Type = TwoPasswordManager.setPasswordPane3_Type1;
      }
      
      private function doLayout() : void
      {
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.height = 260;
         this.background3.x = this.background2.x + 5;
         this.background3.y = this.background2.y + 5;
         this.background3.height = this.background2.height - 10;
         this.processLabel.x = this.background3.x + 5;
         this.processLabel.y = this.background3.y + 5;
         this.problemLabel1.x = this.background3.x + 10;
         this.problemLabel1.y = this.processLabel.y + this.processLabel.height;
         this.comboBox1.x = this.background3.x + 50;
         this.comboBox1.y = this.problemLabel1.y + this.problemLabel1.height;
         this.inputProblem1.x = this.comboBox1.x;
         this.inputProblem1.y = this.comboBox1.y + 1;
         this.resultLabel1.x = this.problemLabel1.x;
         this.resultLabel1.y = this.comboBox1.y + this.comboBox1.height;
         this.resultBg1.x = this.comboBox1.x;
         this.resultBg1.y = this.resultLabel1.y + this.resultLabel1.height;
         this.inputResult1.x = this.resultBg1.x;
         this.inputResult1.y = this.resultBg1.y + 1;
         this.problemLabel2.x = this.problemLabel1.x;
         this.problemLabel2.y = this.resultBg1.y + this.resultBg1.height;
         this.comboBox2.x = this.comboBox1.x;
         this.comboBox2.y = this.problemLabel2.y + this.problemLabel2.height;
         this.inputProblem2.x = this.comboBox1.x;
         this.inputProblem2.y = this.comboBox2.y + 1;
         this.resultLabel2.x = this.problemLabel1.x;
         this.resultLabel2.y = this.comboBox2.y + this.comboBox2.height;
         this.resultBg2.x = this.resultBg1.x;
         this.resultBg2.y = this.resultLabel2.y + this.resultLabel2.height;
         this.inputResult2.x = this.resultBg2.x;
         this.inputResult2.y = this.resultBg2.y + 1;
         this.tishi.x = this.background3.x + 5;
         this.tishi.y = this.resultBg2.y + this.resultBg2.height + 5;
         var _loc1_:int = (background.width - this.lastBtn.width * 2) / 3;
         this.lastBtn.x = _loc1_;
         this.lastBtn.y = this.background2.y + this.background2.height + 5;
         this.nextBtn.x = this.lastBtn.x + this.lastBtn.width + _loc1_;
         this.nextBtn.y = this.lastBtn.y;
      }
      
      override protected function createChildren() : void
      {
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.width = this.background2.width - 10;
         addChild(this.background3);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         _loc1_.color = 16777215;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         _loc1_.size = 12;
         this.comboBox1 = new MComboBox();
         this.comboBox1.width = 210;
         this.comboBox1.inputTextFormat = _loc1_;
         this.comboBox1.dataProvider = new DataProvider(_dataProvider);
         this.comboBox1.dropdown.addEventListener(ListEvent.ITEM_CLICK,this.onSelectProblem1,false,0,true);
         addChild(this.comboBox1);
         this.comboBox2 = new MComboBox();
         this.comboBox2.width = 210;
         this.comboBox2.inputTextFormat = _loc1_;
         this.comboBox2.dataProvider = new DataProvider(_dataProvider);
         this.comboBox2.dropdown.addEventListener(ListEvent.ITEM_CLICK,this.onSelectProblem2,false,0,true);
         addChild(this.comboBox2);
         this.resultBg1 = new MTextInput_background();
         this.resultBg1.width = 210;
         this.resultBg1.height = 23;
         addChild(this.resultBg1);
         this.resultBg2 = new MTextInput_background();
         this.resultBg2.width = 210;
         this.resultBg2.height = 23;
         addChild(this.resultBg2);
         this.processLabel = this.createLabel(LangUtil.get("SEPPASSWORDPANE_3_TEXT_8"),this.background3.width);
         this.problemLabel1 = this.createLabel(LangUtil.get("SEPPASSWORDPANE_3_TEXT_9"),this.background3.width);
         this.resultLabel1 = this.createLabel(LangUtil.get("SEPPASSWORDPANE_3_TEXT_10"),this.background3.width);
         this.problemLabel2 = this.createLabel(LangUtil.get("SEPPASSWORDPANE_3_TEXT_11"),this.background3.width);
         this.resultLabel2 = this.createLabel(LangUtil.get("SEPPASSWORDPANE_3_TEXT_12"),this.background3.width);
         this.inputProblem1 = this.createTextField(this.resultBg1.width - 20,20);
         this.inputProblem1.visible = false;
         this.inputProblem1.maxChars = TwoPasswordManager.maxChar_result;
         this.inputProblem2 = this.createTextField(this.resultBg1.width - 20,20);
         this.inputProblem2.visible = false;
         this.inputProblem2.maxChars = TwoPasswordManager.maxChar_result;
         this.inputResult1 = this.createTextField(this.resultBg1.width,20);
         this.inputResult1.maxChars = TwoPasswordManager.maxChar_result;
         this.inputResult2 = this.createTextField(this.resultBg2.width,20);
         this.inputResult2.maxChars = TwoPasswordManager.maxChar_result;
         this.tishi = new TextField();
         this.tishi.mouseEnabled = this.tishi.selectable = false;
         this.tishi.wordWrap = this.tishi.multiline = true;
         this.tishi.width = this.background3.width;
         this.tishi.htmlText = LangUtil.get("SEPPASSWORDPANE_3_TEXT_13");
         this.tishi.height = this.tishi.textHeight + 6;
         this.tishi.filters = BaseUtil.getGlowFilter();
         addChild(this.tishi);
         this.lastBtn = new MButtonF();
         this.lastBtn.isScale9Grid = false;
         this.lastBtn.width = UIConfig.btn_width_three;
         this.lastBtn.text = LangUtil.get("LAST_BTN_TEXT");
         this.lastBtn.addEventListener(MouseEvent.CLICK,this.onClickLast,false,0,true);
         addChild(this.lastBtn);
         this.nextBtn = new MButtonF();
         this.nextBtn.isScale9Grid = false;
         this.nextBtn.width = UIConfig.btn_width_three;
         this.nextBtn.text = LangUtil.get("NEXT_BTN_TEXT");
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.onClickNext,false,0,true);
         addChild(this.nextBtn);
         this.doLayout();
         title = LangUtil.get("SEPPASSWORDPANE_3_TITLE");
      }
      
      private function createLabel(param1:String, param2:int, param3:String = "left") : MLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.align = param3;
         _loc4_.htmlText = param1;
         _loc4_.width = param2;
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function onClickLast(param1:MouseEvent) : void
      {
         API.resetFocus();
         if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type1)
         {
            API.ui.content.reverseDisplay(UIConfig.SETPASSWORD_PANE2);
            this.onCloseBtnClick(null);
         }
         else if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type2)
         {
            this.updateView(TwoPasswordManager.setPasswordPane3_Type1);
         }
         else if(this.pane_Type == TwoPasswordManager.setPasswordPane3_Type3)
         {
            if(this.inputResult1.text == "" || this.inputResult2.text == "")
            {
               API.ui.addNotice(LangUtil.get("SEPPASSWORDPANE_3_NOTICE_1"));
               return;
            }
            API.client.requestSecondLevelPassword_conformDeletePassword(this.inputProblem1.text,this.inputResult1.text,this.inputProblem2.text,this.inputResult2.text);
         }
      }
      
      private function createTextField(param1:int, param2:int = 20, param3:String = "input", param4:String = "center") : TextField
      {
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.align = param4;
         _loc5_.color = 16777215;
         var _loc6_:TextField = new TextField();
         _loc6_.setTextFormat(_loc5_);
         _loc6_.defaultTextFormat = _loc5_;
         _loc6_.type = param3;
         _loc6_.width = param1;
         _loc6_.height = param2;
         addChild(_loc6_);
         return _loc6_;
      }
   }
}


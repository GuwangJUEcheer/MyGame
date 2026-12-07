package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class DivorceWindow extends MWindow
   {
      
      private var cancelBtn:MButton3;
      
      private var marriageEndBtn:MButton3;
      
      private var background2:Sprite;
      
      private var divorceCoerceBtn:MButton3;
      
      private var desc:TextField;
      
      private var tf:MLabel;
      
      private var descBox:Box;
      
      public function DivorceWindow()
      {
         super();
         this.createUi();
         this.dolayout();
      }
      
      private function showDivorceCoerceMDialog() : void
      {
         MDialog.showMessageDialog(LangUtil.get("DIVORCE_WINDOW_XIWANG_HUAFEI_YUANB_LIJI_FENSHOU"),stage,this.onDivorceCoerceOk,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function onMarriageOk(param1:int) : void
      {
         if(param1 == 1)
         {
            if(API.dataCenter.cashMoney < 100)
            {
               API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            }
            else
            {
               API.client.Friend_requestDivorce(0);
               this.onClickCancelBtn(null);
            }
         }
         else
         {
            this.onClickCancelBtn(null);
         }
      }
      
      private function onDivorceCoerceOk(param1:int) : void
      {
         if(param1 == 1)
         {
            if(API.dataCenter.cashMoney < 886)
            {
               API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            }
            else
            {
               API.client.Friend_requestDivorce(1);
               onCloseBtnClick(null);
            }
         }
         else
         {
            this.onClickCancelBtn(null);
         }
      }
      
      private function showMarriageMDialog() : void
      {
         MDialog.showMessageDialog(LangUtil.get("DIVORCE_WINDOW_XIWANG_LIJI_FENSHOU"),stage,this.onMarriageOk,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function createUi() : void
      {
         background = new MWindow_background();
         background.width = 322;
         background.height = 270;
         addChild(background);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 72;
         addChild(this.background2);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.tf = BaseUtil.getLabel("",16777215,true);
         this.tf.adjustContent = false;
         this.tf.width = this.background2.width;
         this.tf.align = TextFieldAutoSize.CENTER;
         this.tf.htmlText = LangUtil.get("DIVORCE_WINDOW_JIECHU_FUQI_GUANXI");
         this.tf.height = 20;
         addChild(this.tf);
         this.descBox = new Box();
         this.descBox.setSize(this.background2.width,this.background2.height);
         addChild(this.descBox);
         this.desc = new TextField();
         this.desc.mouseEnabled = this.desc.selectable = false;
         this.desc.width = this.background2.width;
         this.desc.wordWrap = this.desc.multiline = true;
         this.desc.htmlText = LangUtil.get("DIVORCE_WINDOW_TF_DESC");
         this.desc.height = this.desc.textHeight + 6;
         this.desc.filters = BaseUtil.getGlowFilter();
         this.descBox.addContentChild(this.desc);
         this.marriageEndBtn = new MButtonF();
         this.marriageEndBtn.width = UIConfig.btn_width_four;
         this.marriageEndBtn.text = LangUtil.get("DIVORCE_WINDOW_HUNYIN_YIJIN");
         this.marriageEndBtn.addEventListener(MouseEvent.CLICK,this.onClickMarriageBtn,false,0,true);
         addChild(this.marriageEndBtn);
         this.divorceCoerceBtn = new MButtonF();
         this.divorceCoerceBtn.width = UIConfig.btn_width_four;
         this.divorceCoerceBtn.text = LangUtil.get("DIVORCE_WINDOW_QIANGZHI_LIHUN");
         this.divorceCoerceBtn.addEventListener(MouseEvent.CLICK,this.onClickDivorceCoerceBtn,false,0,true);
         addChild(this.divorceCoerceBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = LangUtil.get("COMMON_CANCEL");
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn,false,0,true);
         addChild(this.cancelBtn);
         title = LangUtil.get("DIVORCE_WINDOW_TITLE");
      }
      
      private function onClickMarriageBtn(param1:MouseEvent) : void
      {
         this.showMarriageMDialog();
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(null);
      }
      
      private function onClickDivorceCoerceBtn(param1:MouseEvent) : void
      {
         this.showDivorceCoerceMDialog();
      }
      
      private function dolayout() : void
      {
         var _loc1_:int = this.tf.textWidth;
         var _loc2_:int = this.background2.width;
         this.tf.x = this.background2.x;
         this.tf.y = this.background2.y + 2;
         this.descBox.x = this.background2.x + 2;
         this.descBox.y = this.tf.y + this.tf.height;
         var _loc3_:int = (this.background2.width - this.marriageEndBtn.width * 2 - this.cancelBtn.width) / 4;
         this.marriageEndBtn.x = this.background2.x + _loc3_;
         this.marriageEndBtn.y = this.background2.y + this.background2.height + 5;
         this.divorceCoerceBtn.x = this.marriageEndBtn.x + this.divorceCoerceBtn.width + _loc3_;
         this.cancelBtn.x = this.divorceCoerceBtn.x + this.divorceCoerceBtn.width + _loc3_;
         this.divorceCoerceBtn.y = this.cancelBtn.y = this.marriageEndBtn.y;
      }
   }
}


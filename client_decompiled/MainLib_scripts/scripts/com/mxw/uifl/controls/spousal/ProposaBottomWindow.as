package com.mxw.uifl.controls.spousal
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.controls.skill.SkillCell;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class ProposaBottomWindow extends MWindow
   {
      
      private var dingqingjiezhi:MLabel;
      
      private var peidaixiaoguo:MLabel;
      
      public var cell1:ItemWindowCell;
      
      public var cell2:SkillCell;
      
      public var cell3:SkillCell;
      
      public var cell4:ItemWindowCell;
      
      public var cell5:ItemWindowCell;
      
      private var dragModel:DragManager;
      
      private var hunjieSkillArr:Array;
      
      public var tfDesc:TextField;
      
      private var jiezhinengli:MLabel;
      
      public var tf:MLabel;
      
      public var buyBtn:MButton3;
      
      public var inputBtn:MButton3;
      
      private var hunjieEffectArr:Array;
      
      public function ProposaBottomWindow()
      {
         super();
         this.createUi();
      }
      
      public function setHunjieAbility(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            SkillCell(this.hunjieSkillArr[_loc2_]).setCellValue(param1[_loc2_]);
            SkillCell(this.hunjieSkillArr[_loc2_]).floorText.text = param1[_loc2_].floor;
            SkillCell(this.hunjieSkillArr[_loc2_]).setSkillIcon();
            _loc2_++;
         }
      }
      
      public function setYupeiItemData(param1:Object) : void
      {
         ItemWindowCell(this.cell1).setCellValue(param1);
      }
      
      private function onItemUp(param1:MSpriteEvent) : void
      {
      }
      
      public function setHunjieEffect(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            ItemWindowCell(this.hunjieEffectArr[_loc2_]).setCellValue(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      private function onItemDown(param1:MSpriteEvent) : void
      {
      }
      
      public function hideInputCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("ShopBuyCursorF");
         this.inputBtn.selected = false;
         ProposalWindowController.getInstance().isInputYupei = false;
      }
      
      private function createUi() : void
      {
         this.dragModel = DragManager.getInstance();
         this.cell1 = new ItemWindowCell();
         this.cell1.x = 6;
         this.cell1.y = 28;
         addChild(this.cell1);
         this.cell1.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onItemDown,false,0,true);
         this.cell1.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp,false,0,true);
         this.cell1.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut,false,0,true);
         this.cell2 = new SkillCellF();
         this.cell2.x = this.cell1.x + this.cell1.width + 32;
         this.cell2.y = this.cell1.y;
         this.cell2.floorText.text = "";
         addChild(this.cell2);
         this.cell3 = new SkillCellF();
         this.cell3.x = this.cell2.x + this.cell2.width + 7;
         this.cell3.y = this.cell1.y;
         this.cell3.floorText.text = "";
         addChild(this.cell3);
         this.hunjieSkillArr = [this.cell2,this.cell3];
         this.cell4 = new ItemWindowCell();
         this.cell4.x = this.cell3.x + this.cell3.width + 18;
         this.cell4.y = this.cell1.y;
         addChild(this.cell4);
         this.cell5 = new ItemWindowCell();
         this.cell5.x = this.cell4.x + this.cell4.width + 7;
         this.cell5.y = this.cell1.y;
         addChild(this.cell5);
         this.hunjieEffectArr = [this.cell4,this.cell5];
         this.inputBtn = new MButtonF();
         this.inputBtn.x = this.cell5.x + this.cell5.width + 7;
         this.inputBtn.y = this.cell5.y - 5;
         this.inputBtn.width = UIConfig.btn_width_five;
         this.inputBtn.text = LangUtil.get("FANGRU_DINGQING_JIEZHI_BTN_TEXT");
         addChild(this.inputBtn);
         this.buyBtn = new MButtonF();
         this.buyBtn.x = this.inputBtn.x;
         this.buyBtn.y = this.inputBtn.y + this.inputBtn.height + 5;
         this.buyBtn.width = UIConfig.btn_width_five;
         this.buyBtn.text = LangUtil.get("GOUMAI_DINGQING_JIEZHI_BTN_TEXT");
         addChild(this.buyBtn);
         this.inputBtn.addEventListener(MouseEvent.CLICK,this.onClickInputBtn,false,0,true);
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuyBtn,false,0,true);
         this.dingqingjiezhi = BaseUtil.getLabel("",16777215,true);
         this.dingqingjiezhi.adjustContent = false;
         this.dingqingjiezhi.htmlText = LangUtil.get("PROPOSA_BOTTOM_DINGQING_JIEZHI");
         addChild(this.dingqingjiezhi);
         this.jiezhinengli = BaseUtil.getLabel("",16777215,true);
         this.jiezhinengli.adjustContent = false;
         this.jiezhinengli.htmlText = LangUtil.get("PROPOSA_BOTTOM_DINGQING_JIEZHI_NENGLI");
         addChild(this.jiezhinengli);
         this.peidaixiaoguo = BaseUtil.getLabel("",16777215,true);
         this.peidaixiaoguo.adjustContent = false;
         this.peidaixiaoguo.htmlText = LangUtil.get("PROPOSA_BOTTOM_DINGQING_JIEZHI_XIAOGUO");
         addChild(this.peidaixiaoguo);
         this.dingqingjiezhi.width = this.jiezhinengli.width = this.peidaixiaoguo.width = 60;
         this.dingqingjiezhi.height = this.jiezhinengli.height = this.peidaixiaoguo.height = 18;
         this.tf = BaseUtil.getLabel("",16777215,true);
         this.tf.width = this.width;
         this.tf.height = 20;
         this.tf.htmlText = LangUtil.get("PROPOSA_BOTTOM_HUNHOU_NIMEN_KEYI");
         this.tf.x = 0;
         this.tf.y = this.cell5.y + this.cell5.height + 3;
         addChild(this.tf);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.leading = 1;
         var _loc2_:Box = new Box();
         _loc2_.x = 4;
         _loc2_.y = this.tf.y + this.tf.height;
         _loc2_.setSize(380,200);
         addChild(_loc2_);
         this.tfDesc = new TextField();
         this.tfDesc.mouseEnabled = this.tfDesc.selectable = false;
         this.tfDesc.wordWrap = true;
         this.tfDesc.multiline = true;
         this.tfDesc.defaultTextFormat = _loc1_;
         this.tfDesc.setTextFormat(_loc1_);
         this.tfDesc.width = 376;
         this.tfDesc.filters = BaseUtil.getGlowFilter();
         this.tfDesc.htmlText = LangUtil.get("PROPOSA_BOTTOM_TF_DESC");
         this.tfDesc.height = this.tfDesc.textHeight + 6;
         _loc2_.addContentChild(this.tfDesc);
         this.dolayout();
      }
      
      private function onItemOut(param1:MSpriteEvent) : void
      {
      }
      
      private function dolayout() : void
      {
         this.dingqingjiezhi.x = this.cell1.x + (this.cell1.width - this.dingqingjiezhi.textWidth) / 2;
         this.dingqingjiezhi.y = -2;
         this.jiezhinengli.x = this.cell2.x + (this.cell2.width * 2 + 7 - this.dingqingjiezhi.textWidth) / 2;
         this.jiezhinengli.y = this.dingqingjiezhi.y;
         this.peidaixiaoguo.x = this.cell4.x + (this.cell4.width * 2 + 7 - this.peidaixiaoguo.textWidth) / 2;
         this.peidaixiaoguo.y = this.dingqingjiezhi.y;
      }
      
      public function isProposa(param1:Boolean) : void
      {
         this.inputBtn.visible = this.buyBtn.visible = !param1;
      }
      
      private function onClickInputBtn(param1:MouseEvent) : void
      {
         if(this.inputBtn.selected)
         {
            this.hideInputCursor();
         }
         else
         {
            CursorManager.getInstance().showCursorUI("ShopBuyCursorF");
            this.inputBtn.selected = true;
            ProposalWindowController.getInstance().isInputYupei = true;
         }
         API.ui.content.showProposalWindowAndItemWindow();
      }
      
      private function onClickBuyBtn(param1:MouseEvent) : void
      {
         API.ui.content.setCashShopVisible(5);
      }
   }
}


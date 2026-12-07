package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.controls.skill.SkillCell;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class UpdateHunjieWindow extends MWindow
   {
      
      private var nextYupeiAbilityRightCell:SkillCell;
      
      private var nextYupeiEffectRightCell:ItemWindowCell;
      
      private var curHunjieTf:MLabel;
      
      private var curYupeiCell:ItemWindowCell;
      
      private var tishi:TextField;
      
      private var startBtn:MButton3;
      
      private var getBtn:MButton3;
      
      private var curPeidaixiaoguo:MLabel;
      
      private var tishiBox:Box;
      
      private var curSkillList:Array;
      
      private var curHunjienengli:MLabel;
      
      private var curItemList:Array;
      
      private var inputBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var nextYupeiCell:ItemWindowCell;
      
      private var curYupeiAbilityRightCell:SkillCell;
      
      private var nextDingqinghunjie:MLabel;
      
      private var curYupeiaAbilityLeftCell:SkillCell;
      
      private var curDingqinghunjie:MLabel;
      
      private var curYupeiEffectRightCell:ItemWindowCell;
      
      private var nextItemEffect:Array;
      
      private var nextHunjieTf:MLabel;
      
      private var nextSkillList:Array;
      
      private var nextYupeiEffectLeftCell:ItemWindowCell;
      
      private var curItemEffect:Array;
      
      private var nextHunjienengli:MLabel;
      
      private var nextPeidaixiaoguo:MLabel;
      
      private var nextItemData:Object;
      
      private var nextItemList:Array;
      
      private var buyBtn:MButton3;
      
      private var nextYupeiaAbilityLeftCell:SkillCell;
      
      private var curYupeiEffectLeftCell:ItemWindowCell;
      
      public function UpdateHunjieWindow()
      {
         super();
         this.createUi();
      }
      
      private function dolayout() : void
      {
         this.curHunjieTf.x = this.background3.x + 4;
         this.curHunjieTf.y = this.background3.y + 2;
         this.curDingqinghunjie.y = this.curHunjienengli.y = this.curPeidaixiaoguo.y = this.curHunjieTf.y + this.curHunjieTf.height;
         this.curYupeiCell.x = this.background3.x + 20;
         this.curYupeiCell.y = this.curDingqinghunjie.y + this.curDingqinghunjie.height + 4;
         this.curYupeiaAbilityLeftCell.x = this.curYupeiCell.x + this.curYupeiCell.width + 20;
         this.curYupeiaAbilityLeftCell.y = this.curYupeiCell.y;
         this.curYupeiAbilityRightCell.x = this.curYupeiaAbilityLeftCell.x + this.curYupeiaAbilityLeftCell.width + 1;
         this.curYupeiAbilityRightCell.y = this.curYupeiCell.y;
         this.curYupeiEffectLeftCell.x = this.curYupeiAbilityRightCell.x + this.curYupeiAbilityRightCell.width + 10;
         this.curYupeiEffectLeftCell.y = this.curYupeiCell.y;
         this.curYupeiEffectRightCell.x = this.curYupeiEffectLeftCell.x + this.curYupeiEffectLeftCell.width + 1;
         this.curYupeiEffectRightCell.y = this.curYupeiCell.y;
         this.curDingqinghunjie.x = this.curYupeiCell.x + (this.curYupeiCell.width - this.curDingqinghunjie.textWidth) / 2;
         this.curHunjienengli.x = this.curYupeiaAbilityLeftCell.x + (this.curYupeiaAbilityLeftCell.width * 2 + 1 - this.curHunjienengli.textWidth) / 2;
         this.curPeidaixiaoguo.x = this.curYupeiEffectLeftCell.x + (this.curYupeiEffectLeftCell.width * 2 + 1 - this.curPeidaixiaoguo.textWidth) / 2;
         this.nextHunjieTf.x = this.curHunjieTf.x;
         this.nextHunjieTf.y = this.curYupeiCell.y + this.curYupeiCell.height + 2;
         this.nextDingqinghunjie.y = this.nextHunjienengli.y = this.nextPeidaixiaoguo.y = this.nextHunjieTf.y + this.nextHunjieTf.height;
         this.nextYupeiCell.x = this.curYupeiCell.x;
         this.nextYupeiCell.y = this.nextDingqinghunjie.y + this.nextDingqinghunjie.height + 4;
         this.nextYupeiaAbilityLeftCell.x = this.curYupeiaAbilityLeftCell.x;
         this.nextYupeiaAbilityLeftCell.y = this.nextYupeiCell.y;
         this.nextYupeiAbilityRightCell.x = this.curYupeiAbilityRightCell.x;
         this.nextYupeiAbilityRightCell.y = this.nextYupeiCell.y;
         this.nextYupeiEffectLeftCell.x = this.curYupeiEffectLeftCell.x;
         this.nextYupeiEffectLeftCell.y = this.nextYupeiCell.y;
         this.nextYupeiEffectRightCell.x = this.curYupeiEffectRightCell.x;
         this.nextYupeiEffectRightCell.y = this.nextYupeiCell.y;
         this.nextDingqinghunjie.x = this.nextYupeiCell.x + (this.nextYupeiCell.width - this.nextDingqinghunjie.textWidth) / 2;
         this.nextHunjienengli.x = this.nextYupeiaAbilityLeftCell.x + (this.nextYupeiaAbilityLeftCell.width * 2 + 1 - this.nextHunjienengli.textWidth) / 2;
         this.nextPeidaixiaoguo.x = this.nextYupeiEffectLeftCell.x + (this.nextYupeiEffectLeftCell.width * 2 + 1 - this.nextPeidaixiaoguo.textWidth) / 2;
         this.tishiBox.x = this.curHunjieTf.x;
         this.tishiBox.y = this.nextYupeiCell.y + this.nextYupeiCell.height + 4;
         var _loc1_:int = (this.background2.width - this.inputBtn.width - this.buyBtn.width - this.startBtn.width - this.getBtn.width) / 3;
         this.inputBtn.x = this.background2.x;
         this.buyBtn.x = this.inputBtn.x + this.inputBtn.width + _loc1_;
         this.startBtn.x = this.buyBtn.x + this.buyBtn.width + _loc1_;
         this.getBtn.x = this.startBtn.x + this.startBtn.width + _loc1_;
         this.background2.height = this.background3.height + 8;
         background.height = this.background2.height + 73;
         this.inputBtn.y = this.buyBtn.y = this.startBtn.y = this.getBtn.y = this.background2.y + this.background2.height + 5;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.hideInputCursor();
         super.onCloseBtnClick(null);
      }
      
      public function setCurHunjieItemData(param1:Object) : void
      {
         ItemWindowCell(this.curItemList[0]).setCellValue(param1);
      }
      
      private function newTextField() : void
      {
         this.curHunjieTf = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_CUR_PEIDAI_JIEZHI_WEI"),16777215,true);
         this.setLabel(this.curHunjieTf,this.background3.width - 10,20);
         this.curDingqinghunjie = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_DINGQING_JIEZHI"),16777215,true);
         this.setLabel(this.curDingqinghunjie,55,20);
         this.curHunjienengli = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_HUNJIE_NENGLI"),16777215,true);
         this.setLabel(this.curHunjienengli,55,20);
         this.curPeidaixiaoguo = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_PEIDAI_EFFECT"),16777215,true);
         this.setLabel(this.curPeidaixiaoguo,55,20);
         this.nextHunjieTf = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_XIWANG_GENGHUAN_WEI"),16777215,true);
         this.setLabel(this.nextHunjieTf,this.background3.width - 10,20);
         this.nextDingqinghunjie = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_DINGQING_JIEZHI"),16777215,true);
         this.setLabel(this.nextDingqinghunjie,55,20);
         this.nextHunjienengli = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_HUNJIE_NENGLI"),16777215,true);
         this.setLabel(this.nextHunjienengli,55,20);
         this.nextPeidaixiaoguo = BaseUtil.getLabel(LangUtil.get("UPDATE_HUNJIE_WINDOW_PEIDAI_EFFECT"),16777215,true);
         this.setLabel(this.nextPeidaixiaoguo,55,20);
         this.tishiBox = new Box();
         this.tishiBox.setSize(this.background2.width,36);
         addChild(this.tishiBox);
         this.tishi = new TextField();
         this.tishi.mouseEnabled = this.tishi.selectable = false;
         this.tishi.width = this.background2.width;
         this.tishi.wordWrap = this.tishi.multiline = true;
         this.tishi.htmlText = LangUtil.get("UPDATE_HUNJIE_WINDOW_ZHUYI");
         this.tishi.height = this.tishi.textHeight + 6;
         this.tishi.filters = BaseUtil.getGlowFilter();
         this.tishiBox.addContentChild(this.tishi);
      }
      
      private function newCells() : void
      {
         this.curYupeiCell = new ItemWindowCell();
         addChild(this.curYupeiCell);
         this.curYupeiaAbilityLeftCell = new SkillCellF();
         this.curYupeiaAbilityLeftCell.floorText.text = "";
         addChild(this.curYupeiaAbilityLeftCell);
         this.curYupeiAbilityRightCell = new SkillCellF();
         this.curYupeiAbilityRightCell.floorText.text = "";
         addChild(this.curYupeiAbilityRightCell);
         this.curYupeiEffectLeftCell = new ItemWindowCell();
         addChild(this.curYupeiEffectLeftCell);
         this.curYupeiEffectRightCell = new ItemWindowCell();
         addChild(this.curYupeiEffectRightCell);
         this.nextYupeiCell = new ItemWindowCell();
         addChild(this.nextYupeiCell);
         this.nextYupeiaAbilityLeftCell = new SkillCellF();
         this.nextYupeiaAbilityLeftCell.floorText.text = "";
         addChild(this.nextYupeiaAbilityLeftCell);
         this.nextYupeiAbilityRightCell = new SkillCellF();
         this.nextYupeiAbilityRightCell.floorText.text = "";
         addChild(this.nextYupeiAbilityRightCell);
         this.nextYupeiEffectLeftCell = new ItemWindowCell();
         addChild(this.nextYupeiEffectLeftCell);
         this.nextYupeiEffectRightCell = new ItemWindowCell();
         addChild(this.nextYupeiEffectRightCell);
         this.curItemList = [this.curYupeiCell];
         this.curSkillList = [this.curYupeiaAbilityLeftCell,this.curYupeiAbilityRightCell];
         this.curItemEffect = [this.curYupeiEffectLeftCell,this.curYupeiEffectRightCell];
         this.nextItemList = [this.nextYupeiCell,this.nextYupeiEffectLeftCell,this.nextYupeiEffectRightCell];
         this.nextSkillList = [this.nextYupeiaAbilityLeftCell,this.nextYupeiAbilityRightCell];
         this.nextItemEffect = [this.nextYupeiEffectLeftCell,this.nextYupeiEffectRightCell];
      }
      
      private function newBtn() : void
      {
         this.inputBtn = new MButtonF();
         this.inputBtn.width = UIConfig.btn_width_six;
         this.inputBtn.addEventListener(MouseEvent.CLICK,this.onClickInputBtn,false,0,true);
         this.inputBtn.text = LangUtil.get("UPDATE_HUNJIE_WINDOW_FANGRU_DINGQING_JIEZHI");
         addChild(this.inputBtn);
         this.buyBtn = new MButtonF();
         this.buyBtn.width = UIConfig.btn_width_six;
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuyBtn,false,0,true);
         this.buyBtn.text = LangUtil.get("UPDATE_HUNJIE_WINDOW_BUY_DINGQING_JIEZHI");
         addChild(this.buyBtn);
         this.startBtn = new MButtonF();
         this.startBtn.width = UIConfig.btn_width_four;
         this.startBtn.addEventListener(MouseEvent.CLICK,this.onClickStartBtn,false,0,true);
         this.startBtn.text = LangUtil.get("UPDATE_HUNJIE_WINDOW_START_GENGHUAN");
         addChild(this.startBtn);
         this.getBtn = new MButtonF();
         this.getBtn.width = UIConfig.btn_width_five;
         this.getBtn.addEventListener(MouseEvent.CLICK,this.onClickGetBtn,false,0,true);
         this.getBtn.text = LangUtil.get("UPDATE_HUNJIE_WINDOW_GET_JIEZHI");
         addChild(this.getBtn);
      }
      
      public function removeDateCur() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.curSkillList.length)
         {
            SkillCell(this.curSkillList[_loc1_]).removeData();
            SkillCell(this.curSkillList[_loc1_]).floorText.text = "";
            _loc1_++;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.curItemList.length)
         {
            ItemWindowCell(this.curItemList[_loc2_]).removeData();
            _loc2_++;
         }
         var _loc3_:int = 0;
         while(_loc3_ < this.curItemEffect.length)
         {
            ItemWindowCell(this.curItemEffect[_loc3_]).removeData();
            _loc3_++;
         }
      }
      
      public function hideInputCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("ShopBuyCursorF");
         this.inputBtn.selected = false;
         UpdateHunjieWindowController.getInstance().isInputHunjie = false;
      }
      
      private function onClickStartBtn(param1:MouseEvent) : void
      {
         if(ItemWindowCell(this.nextItemList[0]).getCellValue())
         {
            API.client.Friend_requestUpgradeJade(this.nextItemData.id);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("UPDATE_HUNJIE_WINDOW_FANGRU_DINGQING_JIEZHI"));
         }
      }
      
      public function setCurHunjieAbility(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            SkillCell(this.curSkillList[_loc2_]).setCellValue(param1[_loc2_]);
            SkillCell(this.curSkillList[_loc2_]).floorText.text = param1[_loc2_].floor;
            SkillCell(this.curSkillList[_loc2_]).setSkillIcon();
            _loc2_++;
         }
      }
      
      private function createUi() : void
      {
         this.newBackground();
         this.newCells();
         this.newTextField();
         this.newBtn();
         this.dolayout();
      }
      
      public function setNextHunjieItemData(param1:Object) : void
      {
         this.nextItemData = param1;
         ItemWindowCell(this.nextItemList[0]).setCellValue(param1);
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int) : void
      {
         param1.adjustContent = false;
         param1.width = param2;
         param1.height = param3;
         addChild(param1);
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
            UpdateHunjieWindowController.getInstance().isInputHunjie = true;
         }
         if(Boolean(API.ui.content.proposalWindow) && Boolean(API.ui.content.itemFrame))
         {
         }
         API.ui.content.showUpdateHunjieWindowAndItemWindow();
      }
      
      private function onClickBuyBtn(param1:MouseEvent) : void
      {
         API.ui.content.setCashShopVisible(5);
      }
      
      public function setNextHunjieAbility(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            SkillCell(this.nextSkillList[_loc2_]).setCellValue(param1[_loc2_]);
            SkillCell(this.nextSkillList[_loc2_]).floorText.text = param1[_loc2_].floor;
            SkillCell(this.nextSkillList[_loc2_]).setSkillIcon();
            _loc2_++;
         }
      }
      
      public function setHunjieEffect(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            ItemWindowCell(this.curItemEffect[_loc2_]).setCellValue(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      public function setNextEffect(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            ItemWindowCell(this.nextItemEffect[_loc2_]).setCellValue(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      private function onClickGetBtn(param1:MouseEvent) : void
      {
         API.client.Friend_requestGetHalfRing(0);
         this.onCloseBtnClick(null);
      }
      
      public function removeDateNext() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.nextSkillList.length)
         {
            SkillCell(this.nextSkillList[_loc1_]).removeData();
            SkillCell(this.nextSkillList[_loc1_]).floorText.text = "";
            _loc1_++;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.nextItemList.length)
         {
            ItemWindowCell(this.nextItemList[_loc2_]).removeData();
            _loc2_++;
         }
         var _loc3_:int = 0;
         while(_loc3_ < this.nextItemEffect.length)
         {
            ItemWindowCell(this.nextItemEffect[_loc3_]).removeData();
            _loc3_++;
         }
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 330;
         background.height = 498;
         addChild(background);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 40;
         this.background2.width = background.width - 12;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = this.background2.x + 5;
         this.background3.y = this.background2.y + 4;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 220;
         addChild(this.background3);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = LangUtil.get("UPDATE_HUNJIE_WINDOW_TITLE");
      }
   }
}


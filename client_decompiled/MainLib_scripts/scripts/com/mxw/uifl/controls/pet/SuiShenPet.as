package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoPet;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.TradeWindowEvent;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class SuiShenPet extends MWindow
   {
      
      private var selectBtn:MButton3;
      
      private var cancelBtn:MButton3;
      
      private var listBg:Sprite;
      
      private var list:List;
      
      private var petArr:Array;
      
      public var myType:int;
      
      private var shangjiaBtn:MButton3;
      
      public function SuiShenPet()
      {
         super();
         this.myType = TradeWindowEvent.JIAOYI_TYPE;
         this.init();
      }
      
      public function setShangjiaBtnEnbled(param1:Boolean) : void
      {
         this.shangjiaBtn.enabled = param1;
      }
      
      private function init() : void
      {
         background = new MWindowSmall_background();
         background.width = 193;
         background.height = 190;
         addChild(background);
         this.listBg = new MYellow_background();
         this.listBg.width = background.width - 10;
         this.listBg.height = 126;
         this.listBg.x = 6;
         this.listBg.y = 30;
         addChild(this.listBg);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         titleTextField = new TextField();
         addChild(titleTextField);
         title = CN.SUISHENPET_TITLE;
         titleTextField.y = 2;
         closeBtn.x = background.width - closeBtn.width - 4;
         closeBtn.y = 4;
         this.selectBtn = new MButtonF();
         this.selectBtn.width = UIConfig.btn_width_two;
         this.selectBtn.text = CN.MAIL_EXAMINE;
         this.selectBtn.x = UIConfig.BORDER_GAP;
         addChild(this.selectBtn);
         this.shangjiaBtn = new MButtonF();
         this.shangjiaBtn.width = UIConfig.btn_width_two;
         this.shangjiaBtn.text = CN.STALL_UPSHELF_WINDOW_UP_SHELF;
         this.shangjiaBtn.x = (background.width - this.shangjiaBtn.width) / 2;
         addChild(this.shangjiaBtn);
         this.cancelBtn = new MButtonF();
         this.cancelBtn.width = UIConfig.btn_width_two;
         this.cancelBtn.text = CN.COMMON_CANCEL;
         this.cancelBtn.x = background.width - this.cancelBtn.width - UIConfig.BORDER_GAP;
         addChild(this.cancelBtn);
         this.selectBtn.y = this.shangjiaBtn.y = this.cancelBtn.y = this.listBg.y + this.listBg.height + 6;
         this.selectBtn.isScale9Grid = this.shangjiaBtn.isScale9Grid = this.cancelBtn.isScale9Grid = false;
         this.selectBtn.x = this.listBg.x;
         this.cancelBtn.x = background.width - this.cancelBtn.width - 6;
         this.shangjiaBtn.x = (this.cancelBtn.x - this.selectBtn.x - this.selectBtn.width - this.shangjiaBtn.width >> 1) + this.selectBtn.x + this.selectBtn.width;
         this.list = new List();
         this.list.setStyle("cellRenderer",PetItemRenderer);
         this.list.x = 8;
         this.list.y = 34;
         this.list.rowCount = 5;
         this.list.setSize(175,115);
         this.list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.list.verticalScrollPolicy = ScrollPolicy.ON;
         addChild(this.list);
         this.selectBtn.addEventListener(MouseEvent.CLICK,this.onClickselectBtn);
         this.shangjiaBtn.addEventListener(MouseEvent.CLICK,this.onClickShangjiaBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn);
      }
      
      private function onClickShangjiaBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:TradeWindowEvent = null;
         if(Boolean(this.petArr) && this.petArr.length > 0)
         {
            _loc2_ = this.list.selectedIndex;
            _loc3_ = new TradeWindowEvent(TradeWindowEvent.SHANGJIA_PET);
            _loc3_.id = this.petArr[this.list.selectedIndex].uniqueId;
            _loc3_.myType = this.myType;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      private function onClickselectBtn(param1:MouseEvent) : void
      {
         var _loc2_:CocoPet = null;
         if(this.petArr.length > 0)
         {
            _loc2_ = PetDataManage.getInstance().getPetData(this.petArr[this.list.selectedIndex].uniqueId);
            API.ui.content.showPetInfoWindow(_loc2_);
         }
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
      }
      
      public function setData() : void
      {
         this.petArr = PetDataManage.getInstance().getList();
         if(Boolean(this.petArr) && this.petArr.length > 0)
         {
            this.shangjiaBtn.enabled = this.selectBtn.enabled = true;
         }
         else
         {
            this.shangjiaBtn.enabled = this.selectBtn.enabled = false;
         }
         var _loc1_:DataProvider = new DataProvider();
         var _loc2_:int = 0;
         while(_loc2_ < this.petArr.length)
         {
            _loc1_.addItem({
               "name":PetAddValue.getPetDetailName(CocoPet(this.petArr[_loc2_])),
               "level":CocoPet(this.petArr[_loc2_]).level,
               "id":CocoPet(this.petArr[_loc2_]).uniqueId,
               "status":CocoPet(this.petArr[_loc2_]).status,
               "aptitude":CocoPet(this.petArr[_loc2_]).aptitude
            });
            _loc2_++;
         }
         this.list.dataProvider = _loc1_;
         this.list.selectedIndex = 0;
      }
   }
}


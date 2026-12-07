package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.controls.SwitchController;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class PetStudyWindow extends MWindow
   {
      
      private static const UI_MID_7:int = 7;
      
      private static const UI_MID_4:int = 4;
      
      public static const TYPE_LAYER:int = 1;
      
      public static const TYPE_STRONG:int = 2;
      
      public static const TYPE_RONGHUN:int = 3;
      
      private var _tabStrong:PetStrongTab;
      
      private var _btnRongHun:MTabButton;
      
      private var _curType:int = 1;
      
      private var _tabLayer:PetLayerTab;
      
      private var _btnStrong:MTabButton;
      
      private var _bg:Sprite;
      
      private var _configure:Object;
      
      private var _btnJinHun:MTabButton;
      
      private var _petData:PetAddValue;
      
      private var _btnLayer:MTabButton;
      
      private var _tabRongHun:PetRongHunTab;
      
      public function PetStudyWindow()
      {
         super();
         this.mouseEnabled = false;
         super.isDrag = false;
         this.initWindowUI();
         this.setType(TYPE_LAYER,null);
         this._btnLayer.addEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         this._btnStrong.addEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         this._btnRongHun.addEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         this._btnJinHun.addEventListener(MouseEvent.CLICK,this.onMouseClickHand);
      }
      
      private function onMouseClickHand(param1:MouseEvent) : void
      {
         if(param1.target == this._btnLayer)
         {
            this.setType(TYPE_LAYER,this._petData);
         }
         if(param1.target == this._btnStrong)
         {
            this.setType(TYPE_STRONG,this._petData);
         }
         if(param1.target == this._btnRongHun)
         {
            this.setType(TYPE_RONGHUN,this._petData);
         }
         if(param1.target == this._btnJinHun)
         {
            API.ui.addNotice(LangUtil.get("ZAN_SHI_WEI_KAI_FANG"));
         }
      }
      
      public function destroy() : void
      {
         this._btnLayer.removeEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         this._btnStrong.removeEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         this._btnRongHun.removeEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         this._btnJinHun.removeEventListener(MouseEvent.CLICK,this.onMouseClickHand);
         if(this._tabLayer)
         {
            this._tabLayer.destroy();
            this._tabLayer = null;
         }
         if(this._tabStrong)
         {
            this._tabStrong.destroy();
            this._tabStrong = null;
         }
         if(this._tabRongHun)
         {
            this._tabRongHun.destroy();
            this._tabRongHun = null;
         }
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function updatePetSkin(param1:int) : void
      {
         if(this._tabStrong)
         {
            this._tabStrong.setPetSkin(param1);
         }
      }
      
      private function showStrongWindow(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._tabStrong)
            {
               this._tabStrong = new PetStrongTab();
            }
            this.addChild(this._tabStrong);
         }
         else if(this._tabStrong)
         {
            this._tabStrong.destroy();
            removeChild(this._tabStrong);
            this._tabStrong = null;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(parent)
         {
            parent.petTab = null;
         }
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      public function updateItemData() : void
      {
         if(this._curType == TYPE_LAYER)
         {
            this._tabLayer.updateCells();
         }
         else if(this._curType == TYPE_STRONG)
         {
            this._tabStrong.updateCells();
         }
      }
      
      public function update(param1:PetAddValue) : void
      {
         this._petData = param1;
         this._btnJinHun.visible = false;
         if(Boolean(this._petData) && PetManager.getInstance().isWeiShouPet(this._petData.petData.itemId))
         {
            this._btnJinHun.visible = true;
            if(this._curType == TYPE_LAYER)
            {
               this._configure = this.getConfiure();
               if(Boolean(this._configure) && (this._configure.enable == 0 || this._configure.nextPetId == 0))
               {
                  this.setType(TYPE_STRONG,param1);
                  API.ui.addNotice(this._configure.nextPetId == 0 ? CN.PETLAYERTAB_JIN_JIE_PROMPT_1 : CN.PETLAYERTAB_JIN_JIE_PROMPT_2);
                  return;
               }
            }
         }
         this.redrawUI();
      }
      
      private function redrawUI() : void
      {
         if(this._curType == TYPE_LAYER)
         {
            this.showLayerWindow(true);
            this.showStrongWindow(false);
            this.showRongHunWindow(false);
            this._tabLayer.update(this._petData);
         }
         else if(this._curType == TYPE_STRONG)
         {
            this.showLayerWindow(false);
            this.showStrongWindow(true);
            this.showRongHunWindow(false);
            this._tabStrong.update(this._petData);
         }
         else if(this._curType == TYPE_RONGHUN)
         {
            this.showLayerWindow(false);
            this.showStrongWindow(false);
            this.showRongHunWindow(true);
            this._tabRongHun.update(this._petData);
         }
      }
      
      public function get tabStrong() : PetStrongTab
      {
         return this._tabStrong;
      }
      
      private function setPetProps() : void
      {
         if(this._curType == TYPE_LAYER)
         {
            if(this._tabLayer)
            {
               this._tabLayer.setPetZhu(this._petData);
            }
         }
         else if(this._curType == TYPE_STRONG)
         {
            if(this._tabStrong)
            {
               this._tabStrong.update(this._petData);
            }
         }
      }
      
      public function layerResult(param1:int) : void
      {
         if(this._tabLayer)
         {
            this._tabLayer.layerResult(param1);
         }
      }
      
      private function showLayerWindow(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._tabLayer)
            {
               this._tabLayer = new PetLayerTab();
            }
            this.addChild(this._tabLayer);
            this._tabLayer.x = 12;
            this._tabLayer.y = 60;
         }
         else if(this._tabLayer)
         {
            this._tabLayer.destroy();
            removeChild(this._tabLayer);
            this._tabLayer = null;
         }
      }
      
      private function initBtn() : void
      {
         this._btnLayer = new MTabButtonF();
         this._btnLayer.text = CN.PETSTUDYWINDOW_JIN_JIE_TAB;
         this._btnStrong = new MTabButtonF();
         this._btnStrong.text = CN.PETSTUDYWINDOW_STRONG_TAB;
         this._btnRongHun = new MTabButtonF();
         this._btnRongHun.text = LangUtil.get("PET_TAB_RONGHUN");
         this._btnRongHun.visible = !SwitchController.CHONGWURONGHUN_OFF;
         this._btnJinHun = new MTabButtonF();
         this._btnJinHun.text = LangUtil.get("PET_TAB_JINHUA");
         this.addChild(this._btnLayer);
         this.addChild(this._btnStrong);
         this.addChild(this._btnRongHun);
         this.addChild(this._btnJinHun);
         this._btnLayer.isScale9Grid = this._btnStrong.isScale9Grid = this._btnRongHun.isScale9Grid = this._btnJinHun.isScale9Grid = true;
         this._btnLayer.x = UI_MID_4 + UI_MID_7;
         this._btnLayer.y = 27 + UI_MID_4;
         this._btnStrong.x = this._btnLayer.x + this._btnLayer.width;
         this._btnStrong.y = this._btnLayer.y;
         this._btnRongHun.x = this._btnStrong.x + this._btnStrong.width;
         this._btnRongHun.y = this._btnStrong.y;
         this._btnJinHun.x = this._btnRongHun.x + this._btnRongHun.width;
         this._btnJinHun.y = this._btnRongHun.y;
      }
      
      public function updatePetSkills(param1:PetAddValue) : void
      {
         this._petData = param1;
         if(this._curType == TYPE_STRONG)
         {
            this._tabStrong.updatePetSkills(param1);
         }
      }
      
      private function getConfiure() : Object
      {
         var _loc1_:Object = null;
         if(this._petData)
         {
            _loc1_ = PicTool.getPetObject(this._petData.petData.itemId);
            return ObjectAccessor.getFromObject(_loc1_,["info","evolution"]);
         }
         return null;
      }
      
      public function updatePetProps(param1:PetAddValue) : void
      {
         this._petData = param1;
         CallaterManager.callater(this.setPetProps);
      }
      
      private function initWindowUI() : void
      {
         closeBtn = new MWindowCloseBtnF();
         background = new MWindow_background();
         titleBackground = new MPane_background();
         titleTextField = new TextField();
         background.width = 410;
         background.height = 408;
         this.addChild(background);
         this.addChild(titleBackground);
         this.addChild(titleTextField);
         this.addChild(closeBtn);
         title = CN.PET_TAB;
         super.drawWindowLayout();
         this._bg = new MYellow_background();
         this._bg.x = UI_MID_4;
         this._bg.y = 27 + UI_MID_4 + 19;
         this._bg.width = background.width - UI_MID_4 * 2;
         this._bg.height = background.height - UI_MID_4 * 2 - 27 - 19;
         this.addChild(this._bg);
         this.initBtn();
      }
      
      public function setType(param1:int, param2:PetAddValue) : void
      {
         this._curType = param1;
         this._btnLayer.enabled = this._curType == TYPE_LAYER ? false : true;
         this._btnStrong.enabled = this._curType == TYPE_STRONG ? false : true;
         this._btnRongHun.enabled = this._curType == TYPE_RONGHUN ? false : true;
         this._petData = param2;
         this.update(this._petData);
      }
      
      private function showRongHunWindow(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._tabRongHun)
            {
               this._tabRongHun = new PetRongHunTab();
            }
            this._tabRongHun.x = background.x + UIConfig.CONTENT_GAP;
            this._tabRongHun.y = this._btnRongHun.y + this._btnRongHun.height;
            this.addChild(this._tabRongHun);
         }
         else if(this._tabRongHun)
         {
            this._tabRongHun.destroy();
            removeChild(this._tabRongHun);
            this._tabRongHun = null;
         }
      }
      
      public function clearLayerTimeOut() : void
      {
         if(this._tabLayer)
         {
            this._tabLayer.clearLayerTimeOut();
         }
      }
   }
}


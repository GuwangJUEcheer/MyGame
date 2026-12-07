package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.net.client.handlers.channel.LingEquipProcessor;
   import com.mxw.uifl.controls.lingQi.LingQiCell;
   import com.mxw.uifl.controls.renJu.RenJuCell;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.controls.EquipStrengthIconCount;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.byakugan.ByakuganManager;
   import com.mxw.uifl.controls.jieYin.JieYinManager;
   import com.mxw.uifl.controls.jieYin.JieYinPanel;
   import com.mxw.uifl.controls.jingMai.JingMaiPanel;
   import com.mxw.uifl.controls.jingMai.JingMaiSource;
   import com.mxw.uifl.controls.jingMai.ShouLiJianPanel;
   import com.mxw.uifl.controls.jingMai.TishengTongshuPanel;
   import com.mxw.uifl.controls.jingMai.TongshuSource;
   import com.mxw.uifl.controls.jingMai.TongshuWindow;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.kunChong.KunChongManager;
   import com.mxw.uifl.controls.kunChong.KunChongPanel;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanManager;
   import com.mxw.uifl.controls.lunhuiyan.LunHuiYanPanel;
   import com.mxw.uifl.controls.rouQuan.RouQuanManager;
   import com.mxw.uifl.controls.rouQuan.RouQuanPanel;
   import com.mxw.uifl.controls.sage.SageManager;
   import com.mxw.uifl.events.CharWindowEvent;
   import com.mxw.uifl.events.ItemEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import gs.TweenLite;
   
   public class CharWindow2 extends BaseCharWindow
   {
      
      private var _panelFlags:Array;
      
      private var jingMaiPanel:JingMaiPanel;
      
      private var _curXielunyanStage:int;
      
      public var lunHuiYanPanel:LunHuiYanPanel;
      
      private var tongshuPanel:TongshuWindow;
      
      public var rouQuanPanel:RouQuanPanel;
      
      private var shouLiJianPanel:ShouLiJianPanel;
      
      public var kunChongPanel:KunChongPanel;
      
      public var tishengPanel:TishengTongshuPanel;
      
      private var dragManager:DragManager;
      
      public var charPane:CharPane;
      
      public var jieYinPanel:JieYinPanel;
      
      private var hokageCollectionPanel:HokageCollectionPanel;
      
      private var hokageCollectionData:Object;
      
      private var isLoadedEquips:Boolean = false;
      
      private var maskPane:Sprite;
      
      private var lingQiSubPanel:CharPane;
      
      private var lingQiSubReady:Boolean = false;
      
      private var lingQiSubLeftX:Number = 0;
      
      private var lingQiSubRightX:Number = 0;
      
      private var lingQiSubTopY:Number = 0;
      
      private var lingQiSubPitch:Number = 0;
      
      private var lingQiSubBody:Sprite;
      
      private var lastCharData:Object;
      
      public function CharWindow2()
      {
         super();
         dats = [];
         this.init();
      }
      
      public function clearEquipSlot(param1:int) : void
      {
         this.charPane.equipPane.clearSlot(param1);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.dragManager.dragData != null && !UIConfig.isEnableMove)
         {
            this.dragManager.removeDragDataProxy();
         }
         this.charPane.addPointPane.resetData();
         JingMaiSource.getInstance().showChongMaiProgress(false);
         super.onCloseBtnClick(param1);
         TongshuSource.getInstance()._isZidong = false;
         if(this.rouQuanPanel)
         {
            this.rouQuanPanel.hideView();
         }
         if(this.jieYinPanel)
         {
            this.jieYinPanel.hideView();
         }
      }
      
      public function setEquipLingQiData(param1:Array) : void
      {
         this.charPane.equipPane.setLingQiData(param1);
      }
      
      public function setEquipRenJuData(param1:Array) : void
      {
         this.charPane.equipPane.setRenJuData(param1);
      }
      
      public function setAbilityPoint(param1:int) : void
      {
         this.charPane.setAbilityPoint(param1);
      }
      
      override protected function createGongFaPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "baMen":
               if(!this.jingMaiPanel)
               {
                  this.jingMaiPanel = new JingMaiPanel();
               }
               _currentPanel = this.jingMaiPanel;
               break;
            case "rouQuan":
               if(!this.rouQuanPanel)
               {
                  this.rouQuanPanel = new RouQuanPanel(true);
               }
               this.rouQuanPanel.resetView(RouQuanManager.getInstance().rouQuanStage,RouQuanManager.getInstance().rouQuanCount);
               _currentPanel = this.rouQuanPanel;
               break;
            case "kunChong":
               if(API.dataCenter.stats.level < KunChongManager.LIMIT_LEVEL)
               {
                  API.ui.addNotice(CN.replaceString(LangUtil.get("KUNCHONG_OPEN_PROMPT"),KunChongManager.LIMIT_LEVEL));
                  return;
               }
               if(!this.kunChongPanel)
               {
                  this.kunChongPanel = new KunChongPanel(true);
               }
               this.kunChongPanel.updateView(KunChongManager.getInstance().kunChongItems);
               _currentPanel = this.kunChongPanel;
         }
      }
      
      public function updateTishengTongshuView() : void
      {
         var _loc1_:TongshuSource = null;
         if(this.tishengPanel)
         {
            _loc1_ = TongshuSource.getInstance();
            this.tishengPanel.updateView(this._curXielunyanStage,_loc1_._zhufuzhi);
         }
      }
      
      public function onLevelChanged() : void
      {
         this.createButtons();
         this.updateTabButtons();
      }
      
      private function init() : void
      {
         isDestroy = false;
         this.dragManager = DragManager.getInstance();
         title = LangUtil.get("CHARACTOR_TITLE");
         EventManager.addEventListener(CharWindowEvent.STARTMOVE,this.startMove);
      }
      
      public function updateShouLiJianView() : void
      {
         var _loc1_:JingMaiSource = null;
         if(this.shouLiJianPanel)
         {
            _loc1_ = JingMaiSource.getInstance();
            this.shouLiJianPanel.updateView(_loc1_.shouLiJianStage,_loc1_.shouLiJianRealLevel,_loc1_.shouLiJianMaster,_loc1_.isOpenShouLiJian);
         }
      }
      
      public function clearEquipSlotLingQi(param1:int) : void
      {
         this.charPane.equipPane.clearSlotLingQi(param1);
      }
      
      public function clearEquipSlotRenJu(param1:int) : void
      {
         this.charPane.equipPane.clearSlotRenJu(param1);
      }
      
      public function updateTongshuView() : void
      {
         var _loc1_:TongshuSource = null;
         if(this.tongshuPanel)
         {
            _loc1_ = TongshuSource.getInstance();
            this.tongshuPanel.updateView(_loc1_._stage,_loc1_._count);
         }
      }
      
      public function changeShouLiJianTab() : void
      {
         setPanel(0,1);
      }
      
      public function setFame(param1:String) : void
      {
         this.charPane.setFame(param1);
      }
      
      public function changeCharTab() : void
      {
         setPanel(0,0);
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         if(KuaFuManager.getInstance().isInKuaFuBattle)
         {
            setPanel(0,0);
         }
         else
         {
            this.onLevelChanged();
         }
      }
      
      public function setEquipSingleHunjieData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleHunjieData(param1);
      }
      
      public function setFamilyName(param1:String) : void
      {
         this.charPane.setFamilyName(param1);
      }
      
      public function setMyImgChar(param1:int) : void
      {
         this.charPane.setMyImgChar(param1);
      }
      
      public function setData(param1:Object) : void
      {
         this.lastCharData = param1;
         this.charPane.setData(param1);
         this.setAbilityPoint(param1.ability);
      }
      
      public function setEquipSingleData(param1:Object) : void
      {
         this.initEquips();
         this.charPane.equipPane.setSingleData(param1);
      }
      
      override protected function createCharPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "prop":
               if(!this.charPane)
               {
                  this.charPane = new CharPaneF();
                  this.charPane.addEventListener(ItemEvent.USE,this._useItem,false,0,true);
                  this.charPane.isMyself = true;
               }
               _currentPanel = this.charPane;
               break;
            case "shouLiJian":
               if(API.dataCenter.stats.level < JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL)
               {
                  API.ui.addNotice(CN.replaceString(CN.CHAR_OPEN_SHOULIJIAN_TAB_PRPMPT,JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL));
                  return;
               }
               if(!this.shouLiJianPanel)
               {
                  this.shouLiJianPanel = new ShouLiJianPanel();
                  this.shouLiJianPanel.isMyShouLiJian = true;
                  this.updateShouLiJianView();
               }
               this.shouLiJianPanel.showShouLiJIan();
               _currentPanel = this.shouLiJianPanel;
               break;
            case "jieYin":
               if(API.dataCenter.stats.level < JieYinManager.LIMIT_LEVEL)
               {
                  API.ui.addNotice(CN.replaceString(LangUtil.get("JIEYIN_OPEN_PROMPT"),JieYinManager.LIMIT_LEVEL));
                  return;
               }
               if(!this.jieYinPanel)
               {
                  this.jieYinPanel = new JieYinPanel(true);
               }
               this.jieYinPanel.resetView(JieYinManager.getInstance().jieYinStage,JieYinManager.getInstance().jieYinCount);
               this.jieYinPanel.updateZhiZhen(JieYinManager.getInstance().currentJieYinStage);
               _currentPanel = this.jieYinPanel;
               break;
            case "sage":
               SageManager.getInstance().panel.refresh();
               _currentPanel = SageManager.getInstance().panel;
               break;
            case "lingQiSub":
               if(!this.lingQiSubPanel)
               {
                  this.lingQiSubPanel = this.createLingQiSubPanel();
                  LingEquipProcessor.onSubData = this.refreshLingQiSubPanel;
               }
               this.refreshLingQiSubPanel();
               API.client.requestLingQiFaceList();
               _currentPanel = this.lingQiSubPanel;
         }
      }
      
      private function createLingQiSubPanel() : CharPane
      {
         var _loc1_:CharPane = new CharPaneF();
         _loc1_.isMyself = true;
         this.lingQiSubBody = new Sprite();
         return _loc1_;
      }
      
      private function hideLingQiSubEquipment() : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc1_:EquipPane = this.lingQiSubPanel.equipPane;
         while(_loc2_ < _loc1_.numChildren)
         {
            _loc3_ = _loc1_.getChildAt(_loc2_);
            if(_loc3_ is MCell || _loc3_ is EquipStrengthIconCount)
            {
               _loc3_.visible = false;
            }
            _loc2_++;
         }
         _loc1_.seriesEquipSameStageIcon.visible = false;
         _loc1_.seriesEquipPurpleIcon.visible = false;
         _loc1_.seriesEquipFullStarIcon.visible = false;
         _loc1_.seriesEquipFullStoneIcon.visible = false;
      }
      
      private function lingQiSubWorn(param1:int, param2:int) : *
      {
         var _loc4_:* = undefined;
         if(param2 <= 0)
         {
            return null;
         }
         var _loc3_:Array = param1 == -24 ? ItemFactory.createInitRenJuItems(API.dataCenter.renJuItems) : ItemFactory.createInitLingQiItems(API.dataCenter.lingQiItems);
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.position == param1 && _loc4_.id == param2)
            {
               return _loc4_;
            }
         }
         return ItemFactory.createSingleItem(param2);
      }
      
      private function lingQiSubCell(param1:Number, param2:Number, param3:*, param4:String) : void
      {
         var _loc5_:MCell = param4 == "r" ? new RenJuCell() : new LingQiCell();
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.name = param4;
         if(param3)
         {
            _loc5_.setCellValue(param3);
            _loc5_.addEventListener(MouseEvent.CLICK,this.onLingQiSubClick);
         }
         _loc5_.addEventListener(MouseEvent.MOUSE_UP,this.onLingQiSubDrop);
         this.lingQiSubBody.addChild(_loc5_);
      }
      
      public function refreshLingQiSubPanel() : void
      {
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Array = null;
         if(!this.lingQiSubPanel)
         {
            return;
         }
         var _loc1_:EquipPane = this.lingQiSubPanel.equipPane;
         if(!this.lingQiSubReady)
         {
            this.lingQiSubPanel.setMyImgChar(0);
            _loc5_ = 99999;
            _loc6_ = -99999;
            _loc7_ = 99999;
            _loc8_ = -99999;
            while(_loc3_ < 12)
            {
               _loc4_ = _loc1_.getChildByName("cell" + _loc3_);
               if(_loc4_)
               {
                  _loc5_ = Math.min(_loc5_,_loc4_.x);
                  _loc6_ = Math.max(_loc6_,_loc4_.x);
                  _loc7_ = Math.min(_loc7_,_loc4_.y);
                  _loc8_ = Math.max(_loc8_,_loc4_.y);
               }
               _loc3_++;
            }
            this.lingQiSubLeftX = _loc5_;
            this.lingQiSubRightX = _loc6_;
            this.lingQiSubTopY = _loc7_;
            this.lingQiSubPitch = (_loc8_ - _loc7_) / 5;
            this.hideLingQiSubEquipment();
            _loc1_.addChild(this.lingQiSubBody);
            this.lingQiSubReady = true;
         }
         if(this.lastCharData)
         {
            this.lingQiSubPanel.setData(this.lastCharData);
         }
         while(this.lingQiSubBody.numChildren > 0)
         {
            this.lingQiSubBody.removeChildAt(0);
         }
         _loc9_ = this.lingQiSubPitch;
         var _loc2_:Array = [LingEquipProcessor.mainItemId].concat(LingEquipProcessor.subItemIds);
         this.lingQiSubCell(this.lingQiSubLeftX,this.lingQiSubTopY,this.lingQiSubWorn(-24,LingEquipProcessor.mirrorItemId),"r");
         this.lingQiSubCell(this.lingQiSubLeftX,this.lingQiSubTopY + _loc9_,this.lingQiSubWorn(-23,_loc2_[0]),"p0");
         this.lingQiSubCell(this.lingQiSubLeftX,this.lingQiSubTopY + _loc9_ * 2,this.lingQiSubWorn(0,_loc2_[1]),"p1");
         this.lingQiSubCell(this.lingQiSubRightX,this.lingQiSubTopY,this.lingQiSubWorn(0,_loc2_[2]),"p2");
         this.lingQiSubCell(this.lingQiSubRightX,this.lingQiSubTopY + _loc9_,this.lingQiSubWorn(0,_loc2_[3]),"p3");
         this.lingQiSubCell(this.lingQiSubRightX,this.lingQiSubTopY + _loc9_ * 2,this.lingQiSubWorn(0,_loc2_[4]),"p4");
         _loc10_ = LingEquipProcessor.subBag;
         _loc3_ = 0;
         while(Boolean(_loc10_) && _loc3_ < _loc10_.length)
         {
            this.lingQiSubCell(_loc3_ < 3 ? this.lingQiSubLeftX : this.lingQiSubRightX,this.lingQiSubTopY + _loc9_ * (3 + _loc3_ % 3),ItemFactory.createSingleItem(int(_loc10_[_loc3_].itemId)),"b" + int(_loc10_[_loc3_].slot));
            _loc3_++;
         }
      }
      
      private function onLingQiSubClick(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         if(!LingEquipProcessor.current)
         {
            return;
         }
         if(_loc2_.charAt(0) == "b")
         {
            LingEquipProcessor.current.requestLingQiSubEquip(int(_loc2_.substr(1)),-1);
         }
         else if(_loc2_ == "r")
         {
            LingEquipProcessor.current.requestLingQiSubUnequip(5);
         }
         else
         {
            LingEquipProcessor.current.requestLingQiSubUnequip(int(_loc2_.substr(1)));
         }
      }
      
      private function onLingQiSubDrop(param1:MouseEvent) : void
      {
         var _loc2_:DragManager = DragManager.getInstance();
         var _loc3_:String = param1.currentTarget.name;
         if(!_loc2_.dragData || _loc2_.dragSource != DragManager.ITEM_WINDOW || !LingEquipProcessor.current)
         {
            return;
         }
         if(_loc3_ == "r")
         {
            if(ItemType.isItemARenJu(_loc2_.dragData.id))
            {
               API.client.requestMoveItem(_loc2_.dragData.category,_loc2_.dragData.position,-24);
            }
         }
         else if(_loc3_.charAt(0) == "p" && ItemType.isItemALingQi(_loc2_.dragData.id))
         {
            LingEquipProcessor.current.requestLingQiSubEquip(_loc2_.dragData.position,int(_loc3_.substr(1)));
         }
         _loc2_.removeDragDataProxy();
      }
      
      public function clearLingQiEquipSlot(param1:int) : void
      {
         this.charPane.equipPane.clearLingQiEquipSlot(param1);
      }
      
      public function clearRenJuEquipSlot(param1:int) : void
      {
         this.charPane.equipPane.clearRenJuEquipSlot(param1);
      }
      
      public function setEquipSingleShenQiData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleShenQiData(param1);
      }
      
      public function setEquipData(param1:Array) : void
      {
         if(UIConfig._isDataEquipWindow)
         {
            this.charPane.equipPane.setData(param1);
         }
      }
      
      private function onFinishTween() : void
      {
         this.updateTishengTongshuView();
      }
      
      public function setEquipHunjieData(param1:Array) : void
      {
         this.charPane.equipPane.setHunjieData(param1);
      }
      
      public function clearEquipSlotHunjie(param1:int) : void
      {
         this.charPane.equipPane.clearSlotHunjie(param1);
      }
      
      public function changeEightDoorTab() : void
      {
         setPanel(1,0);
      }
      
      override protected function onDatReady() : void
      {
         this.charPane.equipPane.onDatReady();
      }
      
      public function setEquipShenQiData(param1:Array) : void
      {
         this.charPane.equipPane.setShenqiData(param1);
      }
      
      override protected function createBingQiPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         switch(_loc1_)
         {
            case "xieLunYan":
               if(!this.tongshuPanel)
               {
                  this.tongshuPanel = new TongshuWindow();
                  this.updateTongshuView();
               }
               _currentPanel = this.tongshuPanel;
               break;
            case "lunHuiYan":
               if(API.dataCenter.stats.level >= LunHuiYanManager.OPEN_LEVEL)
               {
                  if(!this.lunHuiYanPanel)
                  {
                     this.lunHuiYanPanel = new LunHuiYanPanel(true);
                  }
                  this.lunHuiYanPanel.showInfo(LunHuiYanManager.getInstance().currJieShu,LunHuiYanManager.getInstance().currJingHunCount);
                  _currentPanel = this.lunHuiYanPanel;
                  break;
               }
               API.ui.addNotice(CN.replaceString(LangUtil.get("LUNHUIYAN_OPEN_PROMPT"),LunHuiYanManager.OPEN_LEVEL));
               return;
            case "byakugan":
               ByakuganManager.getInstance().panel.refresh();
               _currentPanel = ByakuganManager.getInstance().panel;
               break;
            case "sage":
               SageManager.getInstance().panel.refresh();
               _currentPanel = SageManager.getInstance().panel;
         }
      }
      
      override protected function createHuoYingShouJiPanel() : void
      {
         var _loc1_:String = this._panelFlags[_panelIndex];
         if(!this.hokageCollectionPanel)
         {
            this.hokageCollectionPanel = new HokageCollectionPanel();
         }
         if(_loc1_ == "petTransformCard")
         {
            this.hokageCollectionPanel.category = HokageCollectionPanel.CATEGORY_PET;
         }
         else
         {
            this.hokageCollectionPanel.category = HokageCollectionPanel.CATEGORY_ROLE;
         }
         if(this.hokageCollectionData)
         {
            this.hokageCollectionPanel.setData(this.hokageCollectionData);
         }
         this.hokageCollectionPanel.requestData();
         _currentPanel = this.hokageCollectionPanel;
      }
      
      private function startMove(param1:CharWindowEvent) : void
      {
         if(!this.tishengPanel)
         {
            this.tishengPanel = new TishengTongshuPanel();
            this.tishengPanel.x = _content.x;
            this.tishengPanel.y = background.height;
            addChild(this.tishengPanel);
         }
         this._curXielunyanStage = param1.stage;
         if(!this.maskPane)
         {
            this.maskPane = BaseUtil.createMask(this,this.tishengPanel,this.tishengPanel.x,background.height - this.tishengPanel.height);
         }
         if(this.tishengPanel.y >= background.height)
         {
            TongshuSource.getInstance()._isStartMove = true;
            this.tishengPanel.setZidongBtnText(TishengTongshuPanel.ZIDONG_TYPE1);
            TweenLite.to(this.tishengPanel,0.6,{
               "y":background.height - this.tishengPanel.height,
               "onComplete":this.onFinishTween
            });
         }
         else
         {
            TongshuSource.getInstance()._isStartMove = false;
            TweenLite.to(this.tishengPanel,0.6,{"y":background.height});
         }
      }
      
      private function updateTabButtons() : void
      {
         var _loc1_:MButton3 = _tabBar.getItemByIndex(2);
         if(SwitchController.XIELUNYAN_OFF && (Boolean(API.dataCenter.stats) && API.dataCenter.stats.level < LunHuiYanManager.OPEN_LEVEL))
         {
            _loc1_.visible = false;
         }
         else
         {
            _loc1_.visible = true;
         }
      }
      
      public function setYiZhiData(param1:int, param2:String) : void
      {
         this.charPane.setYiZhiData(param1,param2);
      }
      
      override protected function selectedTabButtonHandler(param1:Event) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         super.selectedTabButtonHandler(param1);
      }
      
      public function updateEquipSingleData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleData(param1);
      }
      
      public function clearEquipSlotShenQi(param1:int) : void
      {
         this.charPane.equipPane.clearSlotShenQi(param1);
      }
      
      override protected function createPanel() : void
      {
         if(this.shouLiJianPanel == _currentPanel && Boolean(this.shouLiJianPanel))
         {
            this.shouLiJianPanel.hideShouLiJian();
         }
         if(this.rouQuanPanel == _currentPanel && Boolean(this.rouQuanPanel))
         {
            this.rouQuanPanel.hideView();
         }
         if(this.kunChongPanel == _currentPanel && Boolean(this.kunChongPanel))
         {
            this.kunChongPanel.hideView();
         }
         if(this.lunHuiYanPanel == _currentPanel && Boolean(this.lunHuiYanPanel))
         {
            this.lunHuiYanPanel.hideView();
         }
         if(this.jieYinPanel == _currentPanel && Boolean(this.jieYinPanel))
         {
            this.jieYinPanel.hideView();
         }
         super.createPanel();
         if(this.tishengPanel)
         {
            this.tishengPanel.visible = this.tongshuPanel == _currentPanel;
            TongshuSource.getInstance()._isZidong = this.tishengPanel.visible;
         }
      }
      
      public function setEquipSingleLingQiData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleLingQiData(param1);
      }
      
      public function setEquipSingleRenJuData(param1:Object) : void
      {
         this.charPane.equipPane.setSingleRenJuData(param1);
      }
      
      public function initEquips() : void
      {
         var _loc1_:Array = null;
         if(!this.isLoadedEquips)
         {
            _loc1_ = ItemFactory.createInitEqpedItems(API.dataCenter.equippedItems);
            this.setEquipData(_loc1_);
            this.isLoadedEquips = true;
         }
      }
      
      public function updateShouLiJianTriggle() : void
      {
         if(this.shouLiJianPanel)
         {
            this.shouLiJianPanel.updateTriggle();
         }
      }
      
      private function _useItem(param1:ItemEvent) : void
      {
         var _loc2_:ItemEvent = new ItemEvent(ItemEvent.CHAR_WINDOW_USE);
         _loc2_.data = param1.data;
         EventManager.dispatchEvent(_loc2_);
      }
      
      override protected function createButtons() : void
      {
         var _loc1_:Array = new Array();
         this._panelFlags = new Array();
         _buttonContainer.buttonSize = [UIConfig.btn_width_four];
         switch(_tabIndex)
         {
            case 0:
               var _loc2_:Boolean = Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= JieYinManager.LIMIT_LEVEL;
               _loc1_.push(LangUtil.get("CHAR_TAB_BTN_1"));
               this._panelFlags.push("prop");
               if(Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= JingMaiSource.SHOU_LI_JIAN_LIMIT_LEVEL && !SwitchController.SHOULIJIAN_OFF)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_3"));
                  this._panelFlags.push("shouLiJian");
               }
               if(_loc2_)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_JIEYIN"));
                  this._panelFlags.push("jieYin");
               }
               _loc1_.push("仙人");
               this._panelFlags.push("sage");
               _loc1_.push("灵器");
               this._panelFlags.push("lingQiSub");
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 1:
               _loc1_ = [LangUtil.get("CHAR_TAB_BTN_2"),LangUtil.get("ROUQUAN_TAB_NAME")];
               this._panelFlags = ["baMen","rouQuan"];
               if(Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= KunChongManager.LIMIT_LEVEL)
               {
                  _loc1_.push(LangUtil.get("KUNCHONG_TITLE"));
                  this._panelFlags.push("kunChong");
               }
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 2:
               if(!SwitchController.XIELUNYAN_OFF)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_BTN_5"));
                  this._panelFlags.push("xieLunYan");
               }
               if(Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= LunHuiYanManager.OPEN_LEVEL)
               {
                  _loc1_.push(LangUtil.get("CHAR_TAB_LUNHUIYAN"));
                  this._panelFlags.push("lunHuiYan");
               }
               _loc1_.push("白眼");
               this._panelFlags.push("byakugan");
               _buttonContainer.dataProvider = _loc1_;
               break;
            case 3:
               _loc1_ = ["角色变身卡","宠物变身卡"];
               this._panelFlags = ["roleTransformCard","petTransformCard"];
               _buttonContainer.buttonSize = [84];
               _buttonContainer.dataProvider = _loc1_;
               this.forceResizeButtons(84);
         }
         super.createButtons();
      }
      
      private function forceResizeButtons(param1:Number) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:MButton3 = null;
         while(_loc2_ < _buttonContainer.numChildren)
         {
            _loc3_ = _buttonContainer.getChildAt(_loc2_);
            if(_loc3_ is MButton3)
            {
               _loc4_ = _loc3_ as MButton3;
               _loc4_.isScale9Grid = false;
               _loc4_.width = param1;
            }
            _loc2_++;
         }
      }
      
      override protected function updatePanelHandler(param1:Event) : void
      {
         if(this._panelFlags && _buttonContainer.selectedIndex >= 0 && this._panelFlags[_buttonContainer.selectedIndex] == "xianRenMode")
         {
            if(!API.dataCenter.stats || API.dataCenter.stats.level < JieYinManager.LIMIT_LEVEL)
            {
               API.ui.addNotice("很抱歉，只有到达" + JieYinManager.LIMIT_LEVEL + "级的玩家才能开启仙人模式");
            }
            else
            {
               API.ui.addNotice("暂未开启...");
            }
            _buttonContainer.selectedIndex = _panelIndex >= 0 ? _panelIndex : 0;
            return;
         }
         super.updatePanelHandler(param1);
      }
      
      override protected function getTopTabNames() : Array
      {
         var _loc1_:Array = LangUtil.get("CHARWINDOE_TAB_NAMES").split("#");
         _loc1_.push("藏品图鉴");
         return _loc1_;
      }
      
      public function setHokageCollectionData(param1:Object) : void
      {
         this.hokageCollectionData = param1;
         if(this.hokageCollectionPanel)
         {
            this.hokageCollectionPanel.setData(param1);
         }
      }
   }
}


package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class JingMaiPanel extends MUIComponent
   {
      
      private var _zhenqiItem:FormItem2;
      
      private var _zongLanView:Sprite;
      
      private var _maiPromptTextArea:TextArea2;
      
      private var _zongLanProgress:MBar;
      
      private var _maiDescTextArea:TextArea2;
      
      private var _isMyBaMen:Boolean;
      
      public var tabBar:TabButtonBar;
      
      private var _progressLabel:DisplayObject;
      
      private var _imageBg:DisplayObject;
      
      private var _progressView:Sprite;
      
      private var _zhenLong:DisplayObject;
      
      private var _zongLanDesc1:TextArea2;
      
      private var _maiBox:MUIComponent;
      
      private var _maiView:JingMaiChain;
      
      private var _zongLanDesc2:TextArea2;
      
      private var _maiData:MaiStatistic;
      
      private var _maiMap:JingMaiMap;
      
      private var _dataChanged:Boolean;
      
      private var _pointNameItem:FormItem2;
      
      private var _propItem:FormItem2;
      
      private var _throughBtn:MButton3;
      
      private var _zongLanDesc:TextArea2;
      
      public function JingMaiPanel(param1:Boolean = true)
      {
         this._isMyBaMen = param1;
         super();
         setSize(421,367);
         addEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler);
      }
      
      private function addToStageHandler(param1:Event) : void
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler);
         setSkin(MPane_background);
         CallaterManager.callater(this.createView);
      }
      
      private function createProgressView() : void
      {
         this._progressView = new Sprite();
         var _loc1_:Graphics = this._progressView.graphics;
         _loc1_.clear();
         _loc1_.beginFill(0,0.3);
         _loc1_.drawRect(0,0,421,367);
         _loc1_.endFill();
         this._progressView.visible = false;
         addChild(this._progressView);
         this._progressLabel = new MLoading();
         this._progressLabel.scaleX = this._progressLabel.scaleY = 0.8;
         this._progressView.addChild(this._progressLabel);
         this._progressLabel.x = 421 / 2;
         this._progressLabel.y = 367 / 2;
         JingMaiSource.getInstance().progressView = this._progressView;
      }
      
      private function showZongLanView(param1:Boolean) : void
      {
         this._zongLanView.visible = param1;
         this._maiDescTextArea.visible = !param1;
         this._maiPromptTextArea.visible = !param1;
         this._pointNameItem.visible = !param1;
         this._propItem.visible = !param1;
         this._zhenqiItem.visible = !param1;
         this._maiMap.visible = !param1;
         this._maiBox.visible = !param1;
         if(param1)
         {
            this.updateZongLanView();
            if(!this._throughBtn.parent)
            {
               addChild(this._throughBtn);
            }
         }
         else if(this._throughBtn.parent)
         {
            removeChild(this._throughBtn);
         }
      }
      
      private function maiDataChanged(param1:Event) : void
      {
         this.maiData = JingMaiSource.getInstance().maiData;
      }
      
      private function selectedMaiHandler(param1:Event) : void
      {
         if(this._dataChanged)
         {
            this.initView();
         }
         this._maiMap.setMai(this.tabBar.selectedIndex - 1);
         switch(this.tabBar.selectedIndex)
         {
            case 0:
               if(Boolean(param1) && Boolean(param1.type == TabButtonBar.SELECTED_BUTTON) && this._isMyBaMen)
               {
                  JingMaiSource.getInstance().updateData();
               }
               this.showZongLanView(true);
               break;
            case 1:
               this.updateMai(new KaiMen(),this.tabBar.selectedIndex - 1);
               break;
            case 2:
               this.updateMai(new XiuMen(),this.tabBar.selectedIndex - 1);
               break;
            case 3:
               this.updateMai(new ShengMen(),this.tabBar.selectedIndex - 1);
               break;
            case 4:
               this.updateMai(new ShangMen(),this.tabBar.selectedIndex - 1);
               break;
            case 5:
               this.updateMai(new DuMen(),this.tabBar.selectedIndex - 1);
               break;
            case 6:
               this.updateMai(new JingMen(),this.tabBar.selectedIndex - 1);
               break;
            case 7:
               this.updateMai(new JinMen(),this.tabBar.selectedIndex - 1);
               break;
            case 8:
               this.updateMai(new SiMen(),this.tabBar.selectedIndex - 1);
         }
      }
      
      private function createZongLanView() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         var _loc1_:DisplayObject = new MPane_background();
         _loc1_.x = 73;
         _loc1_.width = 339;
         _loc1_.height = 257;
         this._zongLanView.addChild(_loc1_);
         _loc2_ = BaseUtil.getLabel2(LangUtilUI.get("UI_33"),102);
         _loc2_.x = _loc1_.x + 122;
         _loc2_.y = 4;
         this._zongLanView.addChild(_loc2_);
         this._zongLanProgress = new MBarExpF();
         this._zongLanProgress.width = 304;
         this._zongLanProgress.showTitle = false;
         this._zongLanProgress.x = _loc1_.x - 27;
         this._zongLanProgress.y = _loc2_.y + 15;
         this._zongLanView.addChild(this._zongLanProgress);
         this._zongLanDesc = new TextArea2();
         this._zongLanDesc.paddingV = 0;
         this._zongLanDesc.hasGlow = true;
         this._zongLanDesc.setPosition(_loc1_.x + 19,this._zongLanProgress.y + this._zongLanProgress.height - 2);
         this._zongLanDesc.setSize(this._zongLanView.width - 54,50);
         this._zongLanView.addChild(this._zongLanDesc);
         _loc3_ = new LineHPicF();
         _loc3_.x = _loc1_.x + 3;
         _loc3_.y = 87;
         _loc3_.width = _loc1_.width - 6;
         this._zongLanView.addChild(_loc3_);
         this._zongLanDesc1 = new TextArea2();
         this._zongLanDesc1.paddingV = 0;
         this._zongLanDesc1.hasGlow = true;
         this._zongLanDesc1.setPosition(this._zongLanDesc.x,_loc3_.y + 6);
         this._zongLanDesc1.setSize(this._zongLanDesc.width,80);
         this._zongLanView.addChild(this._zongLanDesc1);
         var _loc4_:DisplayObject = new LineHPicF();
         _loc4_.x = _loc3_.x;
         _loc4_.y = 182;
         _loc4_.width = _loc3_.width;
         this._zongLanView.addChild(_loc4_);
         this._zongLanDesc2 = new TextArea2();
         this._zongLanDesc2.paddingV = 0;
         this._zongLanDesc2.hasGlow = true;
         this._zongLanDesc2.setPosition(this._zongLanDesc.x,_loc4_.y + 6);
         this._zongLanDesc2.setSize(this._zongLanDesc.width,64);
         this._zongLanView.addChild(this._zongLanDesc2);
         this._imageBg = new MPane_background();
         this._imageBg.y = _loc1_.y + _loc1_.height + 2;
         this._imageBg.width = 411;
         this._imageBg.height = 101;
         this._zongLanView.addChild(this._imageBg);
      }
      
      public function set maiData(param1:MaiStatistic) : void
      {
         if(!this._maiData || this._maiData.listId != param1.listId)
         {
            this._dataChanged = true;
         }
         else
         {
            this._dataChanged = false;
         }
         this._maiData = param1;
         if(this._maiMap)
         {
            this._maiMap.updatePointTip(this._maiData);
            this.selectedMaiHandler(null);
         }
      }
      
      public function clearPoint() : void
      {
         this._pointNameItem.contentText = " ";
         this._propItem.contentText = " ";
         this._zhenqiItem.contentText = " ";
      }
      
      private function updateZongLanView() : void
      {
         if(this._maiData)
         {
            this._maiMap.updatePointTip(this._maiData);
            this._zongLanProgress.setData(this._maiData.totalExplodedPointCount,this._maiData.totalPointCount);
            if(Boolean(this._zhenLong) && Boolean(this._zhenLong.parent))
            {
               this._zongLanView.removeChild(this._zhenLong);
            }
            this._zhenLong = JingMaiSource.getInstance().getBaMenImage(this._maiData.listId);
            this._zhenLong.y = this._imageBg.y;
            this._zhenLong.x = this._imageBg.x + (this._imageBg.width - 381) / 2;
            this._zongLanView.addChild(this._zhenLong);
            if(this._maiData.listId < JingMaiSource.MAX_MAI && this._maiData.totalExplodedPointCount >= this._maiData.totalPointCount && this._isMyBaMen)
            {
               this._throughBtn.visible = true;
            }
            else
            {
               this._throughBtn.visible = false;
            }
         }
         var _loc1_:Array = JingMaiSource.getInstance().getZongLanString(this._maiData);
         if(_loc1_)
         {
            this._zongLanDesc.htmlText = _loc1_[0];
            this._zongLanDesc1.htmlText = _loc1_[1];
            this._zongLanDesc2.htmlText = _loc1_[2];
         }
      }
      
      public function updatePoint(param1:int) : void
      {
         var _loc2_:JingMaiInfoData = null;
         if(this._maiView)
         {
            _loc2_ = this._maiView.pointData[param1];
            this._pointNameItem.contentText = _loc2_.name;
            this._propItem.contentText = JingMaiSource.getInstance().getPropString(_loc2_.strengthProp,_loc2_.strengthValue);
            this._zhenqiItem.contentText = _loc2_.zhenqi + "";
         }
      }
      
      private function updateMai(param1:JingMaiChain, param2:int) : void
      {
         this.showZongLanView(false);
         param1.isMyBaMen = this._isMyBaMen;
         if(this._maiView)
         {
            this._maiView.destroy();
            this._maiBox.removeChild(this._maiView);
         }
         this._maiView = param1;
         this._maiView.x = 10;
         this._maiView.y = 2;
         this._maiBox.addChild(param1);
         param1.initView(JingMaiSource.getInstance().getMaiPointSource(param2,this._maiData),JingMaiSource.getInstance().getMaiSuccessPoint(param2,this._maiData));
         var _loc3_:Object = JingMaiSource.getInstance().getMaiSource(param2,this._maiData);
         if(_loc3_)
         {
            this._maiDescTextArea.htmlText = "<font color=\'#ffffff\'>" + _loc3_.name + "：<br/>" + _loc3_.desc + "</font>";
            this._maiPromptTextArea.htmlText = CN.replaceString(CN.JINGMAI_PANE1_SAY,_loc3_.name,JingMaiSource.getInstance().getPropString(_loc3_.attr,_loc3_.value));
         }
      }
      
      private function createView() : void
      {
         this._zongLanView = new Sprite();
         this._zongLanView.x = UIConfig.BORDER_GAP;
         this._zongLanView.y = UIConfig.BORDER_GAP;
         addChild(this._zongLanView);
         this.tabBar = new TabButtonBar(MButtonF,false);
         this.tabBar.buttonSize = [57];
         this.tabBar.verticalGap = 4;
         this.tabBar.x = 11;
         this.tabBar.y = UIConfig.BORDER_GAP;
         addChild(this.tabBar);
         this._throughBtn = new MButtonF();
         this._throughBtn.x = this.tabBar.x;
         this._throughBtn.y = this.tabBar.y + 234;
         this._throughBtn.text = CN.JINGMAI_PANE1_TUPO_PINGJING;
         this._throughBtn.visible = false;
         this._throughBtn.addEventListener(MouseEvent.CLICK,this.throughHandler,false,0,true);
         this.createZongLanView();
         this.createProgressView();
         CallaterManager.callater(this.createMaiView);
         this.tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedMaiHandler,false,0,true);
         if(this._isMyBaMen)
         {
            this.maiData = JingMaiSource.getInstance().maiData;
            EventManager.addEventListener(JingMaiSource.MAI_DATA_CHANGED,this.maiDataChanged);
         }
         CallaterManager.callater(this.initView);
         OpenAllMaiPoints.attach(this);
      }
      
      private function throughHandler(param1:MouseEvent) : void
      {
         JingMaiSource.getInstance().showThroughWindow();
      }
      
      private function initView() : void
      {
         this._dataChanged = false;
         var _loc1_:Array = JingMaiSource.getInstance().getMaiNames(this._maiData);
         this.tabBar.dataProvider = _loc1_;
         this.tabBar.selectedIndex = 0;
      }
      
      private function createMaiView() : void
      {
         this._maiBox = new MUIComponent();
         this._maiBox.setSize(210,241);
         this._maiBox.setPosition(76,this.tabBar.y);
         this._maiBox.setSkin(MPane_background);
         addChild(this._maiBox);
         this._maiMap = new JingMaiMap();
         this._maiMap.x = this._maiBox.x + this._maiBox.width + 2;
         this._maiMap.y = this.tabBar.y;
         addChild(this._maiMap);
         this._maiDescTextArea = new TextArea2();
         this._maiDescTextArea.verticalAlign = true;
         this._maiDescTextArea.paddingH = 8;
         this._maiDescTextArea.hasGlow = true;
         this._maiDescTextArea.setSize(227,64);
         this._maiDescTextArea.setPosition(UIConfig.BORDER_GAP,this._maiBox.y + this._maiBox.height + 2);
         MaiDescriptionLayout.fit(this._maiDescTextArea);
         this._maiDescTextArea.setSkin(MPane_background);
         addChild(this._maiDescTextArea);
         this._maiPromptTextArea = new TextArea2();
         this._maiPromptTextArea.verticalAlign = true;
         this._maiPromptTextArea.paddingH = 20;
         this._maiPromptTextArea.hasGlow = true;
         this._maiPromptTextArea.setSize(421 - UIConfig.BORDER_GAP * 2,48);
         this._maiPromptTextArea.setPosition(UIConfig.BORDER_GAP,this._maiDescTextArea.y + this._maiDescTextArea.height + 2);
         this._maiPromptTextArea.setSkin(MPane_background);
         addChild(this._maiPromptTextArea);
         this._pointNameItem = new FormItem2(true);
         this._pointNameItem.setTitleAndContentSize(60,118);
         this._pointNameItem.contentField.align = "left";
         this._pointNameItem.title = CN.JINGMAI_PANE1_POINT_NAME;
         this._pointNameItem.x = this._maiDescTextArea.x + this._maiDescTextArea.width + 4;
         this._pointNameItem.y = this._maiDescTextArea.y;
         addChild(this._pointNameItem);
         this._propItem = new FormItem2(true);
         this._propItem.setTitleAndContentSize(60,118);
         this._propItem.contentField.align = "left";
         this._propItem.title = CN.JINGMAI_PANE1_PROP_ITEM;
         this._propItem.x = this._pointNameItem.x;
         this._propItem.y = this._pointNameItem.y + 22;
         addChild(this._propItem);
         this._zhenqiItem = new FormItem2(true);
         this._zhenqiItem.setTitleAndContentSize(60,118);
         this._zhenqiItem.contentField.align = "left";
         this._zhenqiItem.title = CN.JINGMAI_PANE1_ZHENQI_ALL;
         this._zhenqiItem.x = this._pointNameItem.x;
         this._zhenqiItem.y = this._propItem.y + 22;
         addChild(this._zhenqiItem);
      }
   }
}


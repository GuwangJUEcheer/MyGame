package com.mxw.uifl.controls.famillyshop
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   
   public class FamillyShopWindow extends UIWindow
   {
      
      private var _leftMoney:MTextInput2;
      
      private var _getCoinsTxt:MGlowLabel;
      
      private var iconImg:MovieClip;
      
      private var _paneArr:Array = new Array();
      
      private var _paneSkin:DisplayObject;
      
      private var _pageComponent:PageComponent;
      
      private var _familyCoinsTxt:MGlowLabel;
      
      private var _hLine:LineHPicF;
      
      private var _viewSource:Array = new Array();
      
      public function FamillyShopWindow()
      {
         super(575,435,true);
      }
      
      private function onOpenGXWin(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_GONG_XIAN_WINDOW);
      }
      
      private function getPage(param1:int) : Array
      {
         var _loc2_:int = (param1 - 1) * this._pageComponent.pageItems;
         var _loc3_:int = _loc2_ + this._pageComponent.pageItems;
         if(_loc3_ > this._viewSource.length)
         {
            _loc3_ = int(this._viewSource.length);
         }
         return this._viewSource.slice(_loc2_,_loc3_);
      }
      
      private function setItems(param1:Array) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:ItemPane = null;
         var _loc7_:Object = null;
         var _loc2_:Number = this._paneSkin.x + UIConfig.BORDER_GAP;
         var _loc3_:Number = this._paneSkin.y + UIConfig.BORDER_GAP;
         _loc4_ = new Array();
         _loc4_ = param1 as Array;
         this.removeAllChild();
         _loc5_ = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = new ItemPane();
            _loc6_.x = _loc2_;
            _loc6_.y = _loc3_;
            addChild(_loc6_);
            this._paneArr.push(_loc6_);
            _loc7_ = new Object();
            _loc7_ = _loc4_[_loc5_];
            _loc6_.setData(_loc4_[_loc5_]);
            _loc2_ += _loc6_.width + UIConfig.BORDER_GAP;
            if((_loc5_ + 1) % 3 == 0)
            {
               _loc2_ = this._paneSkin.x + UIConfig.BORDER_GAP;
               _loc3_ += _loc6_.height + UIConfig.BORDER_GAP;
            }
            _loc5_++;
         }
      }
      
      public function setGongXianLeafValue(param1:int) : void
      {
         this._leftMoney.text = param1 + "";
      }
      
      override protected function createChildren() : void
      {
         title = CN.replaceString(LangUtil.get("FAMILLYSHOP_TITLE_LVL"),(FamillyManager.getInstance().famillyLevel - 1).toString());
         this.initUI();
      }
      
      private function removeAllChild() : void
      {
         var _loc2_:ItemPane = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._paneArr.length)
         {
            _loc2_ = this._paneArr[_loc1_] as ItemPane;
            _loc2_.removeEvtListener();
            removeChild(_loc2_);
            _loc2_ = null;
            _loc1_++;
         }
         this._paneArr = [];
      }
      
      private function updatePageHanlder(param1:PageEvent) : void
      {
         this.setItems(this.getPage(this._pageComponent.currentPage));
      }
      
      private function initUI() : void
      {
         _contentBg.height += 20;
         this._paneSkin = new MPane_background();
         this._paneSkin.x = UIConfig.CONTENT_GAP + UIConfig.BORDER_GAP;
         this._paneSkin.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._paneSkin.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._paneSkin.height = 352;
         addChild(this._paneSkin);
         this._hLine = new LineHPicF();
         this._hLine.width = this._paneSkin.width - UIConfig.BORDER_GAP * 2;
         this._hLine.x = this._paneSkin.x + UIConfig.BORDER_GAP;
         this._hLine.y = 367;
         addChild(this._hLine);
         this._pageComponent = new PageComponent(0,9);
         this._pageComponent.x = (_width - this._pageComponent.width) / 2;
         this._pageComponent.y = 370;
         addChild(this._pageComponent);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.updatePageHanlder,false,0,true);
         this._familyCoinsTxt = new MGlowLabel();
         this._familyCoinsTxt.setSize(30,20);
         this._familyCoinsTxt.setPosition(280,400);
         this._familyCoinsTxt.fontSize = 12;
         this._familyCoinsTxt.text = LangUtil.get("FAMILLYSHOP_LEFTGONGXIAN");
         addChild(this._familyCoinsTxt);
         this._leftMoney = new MTextInput2();
         this._leftMoney.width = 80;
         this._leftMoney.hasGlow = true;
         this._leftMoney.setPosition(this._familyCoinsTxt.x + this._familyCoinsTxt.width,this._familyCoinsTxt.y);
         this._leftMoney.enableInput = false;
         this._leftMoney.text = FamillyManager.getInstance().gongXianLeafValue.toString();
         addChild(this._leftMoney);
         this.iconImg = new UISwfMovieClipAgent("UISwf_FamillyShop_ShopIcon",true).mcIgnoreLoading;
         addChild(this.iconImg);
         this.iconImg.x = this._leftMoney.x + 1;
         this.iconImg.y = this._leftMoney.y + 2;
         this._getCoinsTxt = new MGlowLabel();
         this._getCoinsTxt.setSize(30,20);
         this._getCoinsTxt.setPosition(this._leftMoney.x + this._leftMoney.width + UIConfig.BORDER_GAP,this._leftMoney.y);
         this._getCoinsTxt.fontSize = 12;
         this._getCoinsTxt.color = UIConfig.UI_GREEN;
         this._getCoinsTxt.htmlText = LangUtil.get("FAMILLYSHOP_ADDGONGXIAN");
         addChild(this._getCoinsTxt);
         this._getCoinsTxt.buttonMode = true;
         this._getCoinsTxt.addEventListener(MouseEvent.CLICK,this.onOpenGXWin);
      }
      
      public function setData(param1:Array) : void
      {
         if(param1)
         {
            this._viewSource = param1;
            this._pageComponent.reset(this._viewSource.length,9);
            this.setItems(this.getPage(this._pageComponent.currentPage));
         }
      }
   }
}


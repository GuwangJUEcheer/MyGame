package com.mxw.uifl.base.utils
{
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.events.PageEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class PageComponent extends Sprite
   {
      
      private var arrowBtns:Array;
      
      private var _indexEnd:int;
      
      private var _pageSize:int;
      
      private var _indexBegin:int;
      
      private var firstBtn:MButton3;
      
      private var pageText:TextField;
      
      private var lastBtn:MButton3;
      
      private var nextBtn:MButton3;
      
      private var textBtns:Array;
      
      private var pageFormat:TextFormat;
      
      private var _currentPage:int = 1;
      
      private var _pageItems:int;
      
      private var _totalPage:int;
      
      private var preBtn:MButton3;
      
      private var _totalItems:int;
      
      public function PageComponent(param1:int, param2:int = 10, param3:int = 5)
      {
         super();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,10,20);
         graphics.endFill();
         this.pageFormat = new TextFormat();
         this.pageFormat.bold = true;
         this.arrowBtns = [];
         this.textBtns = [];
         this._totalItems = param1;
         this._pageItems = param2;
         this._pageSize = param3;
         this._totalPage = Math.ceil(param1 / this._pageItems);
         this.createArrowBtn();
         this.drawLayout();
      }
      
      public function setButtonDisabled() : void
      {
         this.firstBtn.enabled = this.lastBtn.enabled = this.preBtn.enabled = this.nextBtn.enabled = false;
      }
      
      public function get pageItems() : int
      {
         return this._pageItems;
      }
      
      public function get indexEnd() : int
      {
         return this._indexEnd;
      }
      
      private function drawLayout() : void
      {
         this.preBtn.x = this.firstBtn.width + 2;
         this.pageText.x = this.preBtn.x + this.preBtn.width + 2;
         this.nextBtn.x = this.pageText.x + this.pageText.width + 2;
         this.lastBtn.x = this.nextBtn.x + this.nextBtn.width + 2;
         addChild(this.firstBtn);
         addChild(this.preBtn);
         addChild(this.pageText);
         addChild(this.nextBtn);
         addChild(this.lastBtn);
         width = this.lastBtn.x + this.lastBtn.width;
      }
      
      public function set currentPage(param1:int) : void
      {
         this._currentPage = param1;
         this._indexBegin = (param1 - 1) * this._pageItems;
         this._indexEnd = this._indexBegin + this._pageItems;
         this._indexEnd = this._indexEnd > this._totalItems - 1 ? this._totalItems : this._indexEnd;
         this.pageText.text = this._currentPage + "/" + this._totalPage;
         this.setBtnEnabled();
      }
      
      private function setBtnEnabled() : void
      {
         if(this.currentPage > 1)
         {
            this.firstBtn.enabled = this.preBtn.enabled = true;
         }
         else
         {
            this.firstBtn.enabled = this.preBtn.enabled = false;
         }
         if(this.currentPage < this._totalPage)
         {
            this.nextBtn.enabled = this.lastBtn.enabled = true;
         }
         else
         {
            this.nextBtn.enabled = this.lastBtn.enabled = false;
         }
      }
      
      private function dispathPageEvent() : void
      {
         var _loc1_:PageEvent = new PageEvent(PageEvent.SET_PAGE);
         _loc1_.currentPage = this._currentPage;
         dispatchEvent(_loc1_);
      }
      
      private function createArrowBtn() : void
      {
         this.firstBtn = new MPageFirstBtnF();
         this.preBtn = new MPagePreBtnF();
         this.nextBtn = new MPageNextBtnF();
         this.lastBtn = new MPageEndBtnF();
         this.arrowBtns = [this.firstBtn,this.preBtn,this.nextBtn,this.lastBtn];
         this.firstBtn.addEventListener(MouseEvent.CLICK,this.__onArrowBtnClick,false,0,true);
         this.preBtn.addEventListener(MouseEvent.CLICK,this.__onArrowBtnClick,false,0,true);
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.__onArrowBtnClick,false,0,true);
         this.lastBtn.addEventListener(MouseEvent.CLICK,this.__onArrowBtnClick,false,0,true);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.CENTER;
         _loc1_.letterSpacing = 2;
         this.pageText = new TextField();
         this.pageText.type = TextFieldType.DYNAMIC;
         this.pageText.selectable = false;
         this.pageText.mouseWheelEnabled = false;
         this.pageText.width = 50;
         this.pageText.height = 16;
         this.pageText.textColor = 16777215;
         this.pageText.filters = BaseUtil.getGlowFilter();
         this.pageText.setTextFormat(_loc1_);
         this.pageText.defaultTextFormat = _loc1_;
         this.pageText.text = this.currentPage + "/" + this._totalPage;
         this.currentPage = this._totalPage > 0 ? 1 : 0;
      }
      
      public function reset(param1:int, param2:int) : void
      {
         this._totalItems = param1;
         this._pageItems = param2;
         this._totalPage = Math.ceil(this._totalItems / this._pageItems);
         this.currentPage = 1;
      }
      
      public function set firstAndLastBtnVisible(param1:Boolean) : void
      {
         this.firstBtn.visible = this.lastBtn.visible = param1;
      }
      
      public function get currentPage() : int
      {
         return this._currentPage;
      }
      
      public function destroy() : void
      {
         var _loc1_:MButton3 = null;
         for each(_loc1_ in this.arrowBtns)
         {
            _loc1_.removeEventListener(MouseEvent.CLICK,this.__onArrowBtnClick);
            if(contains(_loc1_))
            {
               removeChild(_loc1_);
            }
            _loc1_ = null;
         }
         this.arrowBtns = [];
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      private function __onArrowBtnClick(param1:MouseEvent) : void
      {
         switch(param1.target)
         {
            case this.firstBtn:
               this.currentPage = 1;
               break;
            case this.preBtn:
               this.currentPage = this._currentPage - 1 < 1 ? 1 : int(this._currentPage - 1);
               break;
            case this.nextBtn:
               this.currentPage = this._currentPage + 1 > this._totalPage ? this._totalPage : int(this._currentPage + 1);
               break;
            case this.lastBtn:
               this.currentPage = this._totalPage;
         }
         this.dispathPageEvent();
      }
      
      public function get indexBegin() : int
      {
         return this._indexBegin;
      }
   }
}


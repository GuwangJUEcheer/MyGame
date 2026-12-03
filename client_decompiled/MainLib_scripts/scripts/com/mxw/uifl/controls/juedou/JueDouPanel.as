package com.mxw.uifl.controls.juedou
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.tools.ImgType;
   import com.mxw.uifl.base.controls.MUIComponent;
   
   public class JueDouPanel extends MUIComponent
   {
      
      private var _cells:Array;
      
      private var _prize:Array;
      
      public function JueDouPanel()
      {
         super();
      }
      
      private function init() : void
      {
         var _loc1_:PrizeInfo = null;
         var _loc2_:JueDouItemCell = null;
         this._cells = [];
         for each(_loc1_ in this._prize)
         {
            _loc2_ = new JueDouItemCell(_loc1_.id);
            _loc2_.updateView(_loc1_);
            _loc2_.y = _loc1_.id * 55;
            addChild(_loc2_);
            this._cells.push(_loc2_);
         }
      }
      
      public function destroy() : void
      {
         var _loc1_:JueDouItemCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.destroy();
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(432,440);
         this.updateView();
      }
      
      public function updateView() : void
      {
         var _loc2_:* = undefined;
         var _loc3_:PrizeInfo = null;
         this.destroy();
         this._prize = [];
         var _loc1_:Object = ImgUtil.getImg(ImgType.LocalPk,"prize");
         if(!_loc1_)
         {
            return;
         }
         for(_loc2_ in _loc1_)
         {
            _loc3_ = new PrizeInfo();
            _loc3_.id = _loc2_;
            _loc3_.desc = _loc1_[_loc2_]["desc"];
            _loc3_.decoedPrize(_loc1_[_loc2_]["prizes"]);
            _loc3_.reqStage = _loc1_[_loc2_]["reqStage"];
            _loc3_.type = _loc1_[_loc2_]["type"];
            _loc3_.curStage = this.getCurStageByType(_loc3_.type);
            this._prize.push(_loc3_);
         }
         this._prize.sortOn("id",Array.NUMERIC);
         setSize(432,Math.max(440,this._prize.length * 55));
         this.init();
      }
      
      private function getCurStageByType(param1:String) : int
      {
         switch((param1 || "").toLowerCase())
         {
            case "join":
               return JueDouManager.getInstance().pkCnt;
            case "win":
               return JueDouManager.getInstance().winCnt;
            case "cwin":
               return JueDouManager.getInstance().maxContinuousWinToday;
            default:
               return 0;
         }
      }
   }
}

